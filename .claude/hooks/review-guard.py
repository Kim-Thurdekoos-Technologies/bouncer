#!/usr/bin/env python3
"""PreToolUse guard capping merge-review rounds, docs-only fan-out, nested/total subagents, and Antigravity lens model.

Supports Antigravity (--antigravity: JSON stdout, exit 0) and Claude Code (--claude: exit 0/2).
"""
from __future__ import annotations

import fcntl
import json
import os
import re
import sys
import tempfile
from pathlib import Path
from typing import Any

HEX40_RE = re.compile(r"^[0-9a-fA-F]{40}$")
EV_ANCHOR_RE = re.compile(r"Evidence\s+folder\s*:\s*`?((?:/[^\s`'\"<>]+)?\.bouncer-dev/review/([^\s/`'\"<>]+))", re.I)
EV_RE = re.compile(r"((?:/[^\s`'\"<>]+)?\.bouncer-dev/review/([^\s/`'\"<>]+))")
MD_TREE_RE = re.compile(r"^\| Tree judged \| `([0-9a-fA-F]{40})` \|$", re.M)
MD_EXTRA_RE = re.compile(r"^\| Review round \|[^\n]*extra round approved[^\n]*\|$", re.I | re.M)
PROMPT_TREE_RE = re.compile(r"(?:tree(?:\s+hash)?|tree\s+judged)\s*[:=]?\s*`?([0-9a-fA-F]{40})`?", re.I)
ROLE_RE = re.compile(r"\b(lens|refut\w*|blind\s+review\w*|merge[- ]review\w*)\b", re.I)
REFUTER_ROLE_RE = re.compile(r"refut", re.I)
REFUTER_PROMPT_RE = re.compile(r"merge-refuter|\*\*REFUTED\*\*", re.I)
PROMPT_REV_RE = re.compile(r"(?:evidence\s+folder\s*:|merge-lens|merge-refuter)", re.I)
CTX_REV_RE = re.compile(r"(?:\blens\b|\bverdict\b|change\.diff|tree\s+hash)", re.I)
VALID_MODELS = frozenset({"flash", "flash_lite", "pro"})

MAX_ROUNDS, MAX_CODE_LENSES, MAX_DOCS_LENSES, MAX_REFUTERS = 2, 4, 1, 4
_ms = os.environ.get("BOUNCER_MAX_SESSION_SUBAGENTS", "").strip()
MAX_SESSION = int(_ms) if _ms.isdigit() and int(_ms) > 0 else 32
_rm = os.environ.get("BOUNCER_REVIEW_MODEL", "flash").strip()
FAST_MODEL = _rm if _rm in VALID_MODELS else ""
MAX_FILE_BYTES = 65536


def _emit(is_agy: bool, decision: str, reason: str = "", overwrite: dict[str, Any] | None = None) -> int:
    if is_agy:
        out: dict[str, Any] = {"decision": decision}
        if reason:
            out["reason"] = reason
        if overwrite:
            out["overwrite"] = overwrite
        sys.stdout.write(json.dumps(out, separators=(",", ":")) + "\n")
        return 0
    if decision == "deny":
        sys.stderr.write(f"{reason}\n")
        return 2
    return 0


def _read_bounded(path: Path, limit: int = MAX_FILE_BYTES) -> tuple[str, bool]:
    try:
        if not path.is_file() or path.is_symlink():
            return "", False
        with path.open("r", encoding="utf-8", errors="replace") as fh:
            data = fh.read(limit + 1)
        return (data[:limit], len(data) > limit)
    except OSError:
        return "", False


def _inspect_evidence(prompt: str, cwd: str, workspaces: list[str]) -> tuple[str, str, str, bool, bool, str]:
    pr_key, pr_label, tree, docs_only, extra_ok = "unscoped", "unscoped-review", "", False, False
    m = EV_ANCHOR_RE.search(prompt) or EV_RE.search(prompt)
    if m:
        raw_ev, entry = m.group(1).rstrip(",;:)"), m.group(2).rstrip(",;:)")
        short_ev = raw_ev[:160]
        if "\x00" in raw_ev or entry in {"", ".", ".."} or "/" in entry or ".." in Path(raw_ev).parts:
            return "", "", "", False, False, f"review-guard: invalid evidence folder path '{short_ev}'."
        allowed = [Path(b).resolve() for b in (cwd, *workspaces) if "\x00" not in b and b.startswith("/") and Path(b).exists()]
        candidates = [Path(raw_ev)] if raw_ev.startswith("/") else [b / raw_ev for b in allowed]
        ev_dir: Path | None = None
        for cand in candidates:
            if cand.is_symlink() or cand.parent.is_symlink():
                return "", "", "", False, False, f"review-guard: symlink evidence folder '{short_ev}' is refused."
            if not cand.is_dir():
                continue
            parent, resolved = cand.parent, cand.resolve()
            if parent.name != "review" or parent.parent.name != ".bouncer-dev" or resolved.parent != parent.resolve():
                return "", "", "", False, False, f"review-guard: invalid evidence folder '{short_ev}'."
            if not allowed or not any(resolved == r or r in resolved.parents for r in allowed):
                return "", "", "", False, False, f"review-guard: evidence folder '{short_ev}' is outside the workspace."
            ev_dir = resolved
            break
        if ev_dir is None:
            if raw_ev.startswith("/") and (not allowed or not any(Path(raw_ev).resolve() == r or r in Path(raw_ev).resolve().parents for r in allowed)):
                return "", "", "", False, False, f"review-guard: evidence folder '{short_ev}' is outside the workspace."
            if HEX40_RE.match(entry):
                tree = entry.lower()
                checkout = Path(raw_ev.split(".bouncer-dev/review/")[0].rstrip("/") or cwd or "checkout")
                pr_key, pr_label = str(checkout), checkout.name or "checkout"
            else:
                pr_key, pr_label = raw_ev[:200], entry[:80]
        else:
            if HEX40_RE.match(entry):
                tree, checkout = entry.lower(), ev_dir.parent.parent.parent
                pr_key, pr_label = str(checkout), checkout.name or "checkout"
            else:
                pr_key, pr_label = str(ev_dir), entry
            ev_md, _ = _read_bounded(ev_dir / "evidence.md")
            header = ev_md.split("\n## Checks, step by step", 1)[0]
            if not tree:
                mt = MD_TREE_RE.search(header)
                tree = mt.group(1).lower() if mt else ""
            extra_ok = bool(MD_EXTRA_RE.search(header))
            raw_files, truncated = _read_bounded(ev_dir / "files.txt")
            lines = [ln.strip() for ln in raw_files.splitlines() if ln.strip()]
            docs_only = (not truncated) and bool(lines) and all(ln.lower().endswith(".md") for ln in lines)
    if not tree:
        mp = PROMPT_TREE_RE.search(prompt)
        tree = mp.group(1).lower() if mp else "no-tree"
    return pr_key, pr_label, tree, docs_only, extra_ok, ""


def main(argv: list[str]) -> int:
    forced = True if "--antigravity" in argv else (False if "--claude" in argv else None)
    unknown = [a for a in argv if a not in {"--antigravity", "--claude"}]
    if unknown:
        return _emit(forced is True, "deny", f"review-guard: unknown argument {unknown[0]!r}.")

    raw = sys.stdin.read(1_048_576)
    try:
        payload = json.loads(raw)
    except json.JSONDecodeError:
        return _emit(forced if forced is not None else ('"toolCall"' in raw or '"hookEventName"' in raw), "deny", "review-guard: hook input is not valid JSON.")
    if not isinstance(payload, dict):
        return _emit(bool(forced), "deny", "review-guard: hook input must be a JSON object.")

    is_agy = forced if forced is not None else ("toolCall" in payload or "hookEventName" in payload)
    if is_agy:
        tc = payload.get("toolCall")
        if not isinstance(tc, dict) or not isinstance(tc.get("args"), dict):
            return _emit(True, "deny", "review-guard: hook input missing toolCall.args.")
        call_id, args = str(tc.get("id") or ""), tc["args"]
        type_name, role, prompt, model = (str(args.get(k) or "") for k in ("TypeName", "Role", "Prompt", "Model"))
        conv_id, root_id = str(payload.get("conversationId") or ""), str(payload.get("rootConversationId") or payload.get("conversationId") or "default")
        cwd, ws_raw = str(payload.get("cwd") or ""), payload.get("workspacePaths")
        workspaces = [str(w) for w in ws_raw if isinstance(w, str)] if isinstance(ws_raw, list) else []
    else:
        ti = payload.get("tool_input")
        if not isinstance(ti, dict):
            return _emit(False, "deny", "review-guard: hook input missing tool_input.")
        call_id, type_name = str(payload.get("tool_use_id") or ""), str(ti.get("subagent_type") or ti.get("type") or "")
        role, prompt, model = str(ti.get("description") or ti.get("name") or ""), str(ti.get("prompt") or ""), str(ti.get("model") or "")
        conv_id = root_id = str(payload.get("session_id") or "default")
        cwd = str(payload.get("cwd") or "")
        workspaces = [cwd] if cwd else []

    if conv_id and root_id and conv_id != root_id:
        return _emit(is_agy, "deny", "review-guard: nested subagents are blocked. Return findings to the caller.")

    custom = os.environ.get("BOUNCER_REVIEW_GUARD_STATE_DIR", "").strip()
    sdir = Path(custom) if custom else Path(tempfile.gettempdir()) / f"bouncer-review-guard-{os.getuid()}"
    sdir.mkdir(mode=0o700, parents=True, exist_ok=True)
    key = re.sub(r"[^A-Za-z0-9_-]+", "_", root_id.strip())[:120] or "default"
    lock_path, state_path = sdir / f"{key}.lock", sdir / f"{key}.json"

    with lock_path.open("a+", encoding="utf-8") as lf:
        fcntl.flock(lf.fileno(), fcntl.LOCK_EX)
        state: dict[str, Any] = {"total": 0, "seen_calls": {}, "prs": {}}
        if state_path.is_file():
            raw_state, state_trunc = _read_bounded(state_path, limit=524288)
            try:
                loaded = json.loads(raw_state) if raw_state and not state_trunc else None
                if not isinstance(loaded, dict):
                    return _emit(is_agy, "deny", "review-guard: guard state file is unreadable or corrupt; start a fresh session.")
                state = {"total": int(loaded.get("total", 0)), "seen_calls": dict(loaded.get("seen_calls", {})), "prs": dict(loaded.get("prs", {}))}
            except (ValueError, TypeError):
                return _emit(is_agy, "deny", "review-guard: guard state file is unreadable or corrupt; start a fresh session.")
        if call_id and call_id in state["seen_calls"]:
            c = state["seen_calls"][call_id]
            return _emit(is_agy, str(c.get("decision", "allow")), str(c.get("reason", "")), c.get("overwrite"))

        def finish(decision: str, reason: str = "", overwrite: dict[str, Any] | None = None) -> int:
            if call_id:
                seen = state["seen_calls"]
                seen[call_id] = {"decision": decision, "reason": reason[:300], "overwrite": overwrite}
                while len(seen) > 200:
                    seen.pop(next(iter(seen)))
            tmp = state_path.with_suffix(".tmp")
            tmp.write_text(json.dumps(state, sort_keys=True), encoding="utf-8")
            os.replace(tmp, state_path)
            return _emit(is_agy, decision, reason, overwrite)

        if state["total"] >= MAX_SESSION:
            return finish("deny", f"review-guard: session subagent limit reached ({state['total']}/{MAX_SESSION}). Stop and report to Mia.")

        is_review = (
            type_name.lower() in {"merge-lens", "merge-refuter"}
            or bool(ROLE_RE.search(role) or PROMPT_REV_RE.search(prompt))
            or (".bouncer-dev/review/" in prompt and bool(CTX_REV_RE.search(prompt)))
        )
        if not is_review:
            state["total"] += 1
            return finish("allow")

        is_refuter = type_name.lower() == "merge-refuter" or bool(REFUTER_ROLE_RE.search(role) or REFUTER_PROMPT_RE.search(prompt))
        pr_key, pr_label, tree, docs_only, extra_ok, err = _inspect_evidence(prompt, cwd, workspaces)
        if err:
            return finish("deny", err)
        pr = state["prs"].setdefault(pr_key, {"rounds": [], "lenses": {}, "refuters": {}})
        rounds: list[str] = pr["rounds"]
        if tree not in rounds:
            if len(rounds) >= MAX_ROUNDS and not extra_ok:
                return finish("deny", f"review-guard: '{pr_label}' already used {len(rounds)}/{MAX_ROUNDS} blind review rounds ({', '.join(r[:12] for r in rounds)}). Stop and report to Mia.")
            rounds.append(tree)

        bucket = "refuters" if is_refuter else "lenses"
        cap = MAX_REFUTERS if is_refuter else (MAX_DOCS_LENSES if docs_only else MAX_CODE_LENSES)
        used = int(pr[bucket].get(tree, 0))
        if used >= cap:
            if docs_only and not is_refuter:
                return finish("deny", f"review-guard: '{pr_label}' changes only Markdown files — capped at {cap} combined reviewer per round (used {used}/{cap} on {tree[:12]}).")
            return finish("deny", f"review-guard: '{pr_label}' reached the per-round limit of {cap} {bucket} on {tree[:12]} ({used}/{cap}). Stop or escalate to Mia.")

        pr[bucket][tree] = used + 1
        state["total"] += 1
        overwrite = {"Model": FAST_MODEL} if (is_agy and FAST_MODEL and model in {"", "inherit", "pro"} and model != FAST_MODEL) else None
        return finish("allow", overwrite=overwrite)


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
