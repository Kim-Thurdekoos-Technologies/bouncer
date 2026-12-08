//! Integration tests for reasoned exceptions and hash-bound finding acceptance.

#![allow(clippy::unwrap_used, reason = "test fixtures use valid static inputs")]

mod checking_core {
    use std::collections::{BTreeMap, BTreeSet};
    use std::fmt::Debug;

    use bouncer_core::exceptions::{
        BlockStatus::{self, *},
        ExceptionError::{self, *},
        ExceptionGate, HashBoundException as Record,
    };

    fn set(items: &[&str]) -> BTreeSet<String> {
        items.iter().map(|s| (*s).to_owned()).collect()
    }

    fn rec(actor: &str, reason: &str, hash: &str) -> Record {
        Record {
            actor: actor.into(),
            reason: reason.into(),
            content_hash: hash.into(),
        }
    }

    fn blocked(h: &str, open: &[&str], acc: &[(&str, Record)]) -> BlockStatus {
        Blocked {
            hash: h.into(),
            open: set(open),
            accepted: acc.iter().map(|(k, v)| ((*k).into(), v.clone())).collect(),
        }
    }

    fn gate(go_on: bool, stages: &[&str], h: &str, keys: &[&str]) -> ExceptionGate {
        let mut g = ExceptionGate::new("alex", go_on, stages).unwrap();
        g.block(h, set(keys)).unwrap();
        g
    }

    fn sync<'a>(g: &'a mut ExceptionGate, h: &str) -> &'a BlockStatus {
        g.update_content_hash(h).unwrap();
        g.status()
    }

    fn bad<T: Debug>(res: Result<T, ExceptionError>, want: &ExceptionError, msg: &str) {
        let err = res.unwrap_err();
        assert_eq!(&err, want);
        assert_eq!(err.to_string(), msg);
    }

    fn blank<T: Debug>(res: Result<T, ExceptionError>, field: &'static str) {
        let msg = format!("{field} must not be blank");
        bad(res, &BlankInput(field), &msg);
    }

    fn refuse_all(g: &mut ExceptionGate, by: &str, err: &ExceptionError, msg: &str) {
        let before = g.clone();
        bad(g.accept_finding(by, "f1", "why"), err, msg);
        bad(g.go_on(by, "why"), err, msg);
        bad(g.send_back(by, "rework", "why"), err, msg);
        bad(g.retry(by), err, msg);
        assert_eq!(*g, before);
    }

    #[test]
    fn accepts_findings_until_block_clears() {
        let mut g = gate(true, &["rework"], "h1", &["f1", "f2"]);
        assert_eq!(g.status(), &blocked("h1", &["f1", "f2"], &[]));
        let r1 = rec("alex", "variance", "h1");
        g.accept_finding("alex", "f1", "variance").unwrap();
        assert_eq!(g.status(), &blocked("h1", &["f2"], &[("f1", r1.clone())]));
        let r2 = rec("alex", "waived", "h1");
        let acc = BTreeMap::from([("f1".into(), r1), ("f2".into(), r2)]);
        g.accept_finding("alex", "f2", "waived").unwrap();
        assert_eq!(g.status(), &ClearedByFindings("h1".into(), acc));
    }

    #[test]
    fn expires_exceptions_on_content_change() {
        let mut g = gate(true, &["rework"], "h1", &["f1", "f2"]);
        g.accept_finding("alex", "f1", "ok 1").unwrap();
        g.accept_finding("alex", "f2", "ok 2").unwrap();
        let done = g.status().clone();
        assert!(matches!(done, ClearedByFindings(..)));
        assert_eq!(sync(&mut g, "h1"), &done);
        assert_eq!(sync(&mut g, "h2"), &blocked("h2", &["f1", "f2"], &[]));
        g.accept_finding("alex", "f1", "partial").unwrap();
        let mid = blocked("h2", &["f2"], &[("f1", rec("alex", "partial", "h2"))]);
        assert_eq!(sync(&mut g, "h2"), &mid);
        assert_eq!(sync(&mut g, "h3"), &blocked("h3", &["f1", "f2"], &[]));
        g.accept_finding("alex", "f1", "partial").unwrap();
        g.go_on("alex", "proceed").unwrap();
        let go = ClearedByGoOn(rec("alex", "proceed", "h3"));
        assert_eq!(sync(&mut g, "h3"), &go);
        assert_eq!(sync(&mut g, "h4"), &blocked("h4", &["f1", "f2"], &[]));
    }

    #[test]
    fn applies_send_back_go_on_and_retry() {
        let mut g = gate(true, &["rework", "prep"], "h1", &["f1"]);
        g.send_back("alex", "rework", "fix").unwrap();
        let sb = SentBack("alex".into(), "rework".into(), "fix".into());
        assert_eq!(sync(&mut g, "h1b"), &sb);
        g.block("h2", set(&["f2"])).unwrap();
        assert_eq!(g.status(), &blocked("h2", &["f2"], &[]));
        g.go_on("alex", "risk").unwrap();
        assert_eq!(g.status(), &ClearedByGoOn(rec("alex", "risk", "h2")));
        g.block("h3", set(&["f3"])).unwrap();
        g.retry("alex").unwrap();
        assert_eq!(sync(&mut g, "h4"), &Retried("alex".into()));
    }

    #[test]
    fn refuses_invalid_exception_and_retry() {
        let nb = "check is not blocked";
        let mut fresh = ExceptionGate::new("alex", true, &["rework"]).unwrap();
        assert_eq!(sync(&mut fresh, "h0"), &Unblocked);
        refuse_all(&mut fresh, "alex", &NotBlocked, nb);
        let mut g = gate(true, &["rework"], "h1", &["f1", "f2"]);
        let u_err = UnauthorizedActor("jordan".into());
        refuse_all(&mut g, "jordan", &u_err, "actor 'jordan' is not authorized");
        let before = g.clone();
        for raw in ["", " ", "\t\n "] {
            blank(g.accept_finding("alex", "f1", raw), "reason");
            blank(g.go_on("alex", raw), "reason");
            blank(g.send_back("alex", "rework", raw), "reason");
        }
        let bad_st = |r, s: &str| {
            let m = format!("stage '{s}' is not allowed");
            bad(r, &DisallowedStage(s.into()), &m);
        };
        bad_st(g.send_back("alex", "later", "why"), "later");
        let uk = UnknownFinding("missing".into());
        let um = "unknown finding 'missing'";
        bad(g.accept_finding("alex", "missing", "why"), &uk, um);
        assert_eq!(g, before);
        g.accept_finding("alex", "f1", "ok 1").unwrap();
        let (after_one, dup) = (g.clone(), AlreadyAccepted("f1".into()));
        let dm = "finding 'f1' is already accepted";
        bad(g.accept_finding("alex", "f1", "again"), &dup, dm);
        assert_eq!(g, after_one);
        g.accept_finding("alex", "f2", "ok 2").unwrap();
        refuse_all(&mut g, "alex", &NotBlocked, nb);
        let mut go_done = gate(true, &["rework"], "h1", &["f1"]);
        go_done.go_on("alex", "proceed").unwrap();
        refuse_all(&mut go_done, "alex", &NotBlocked, nb);
        let mut strict = gate(false, &[], "h1", &["f1"]);
        let (s_before, gm) = (strict.clone(), "go-on is not allowed");
        bad(strict.go_on("alex", "force"), &GoOnDisallowed, gm);
        bad_st(strict.send_back("alex", "rework", "back"), "rework");
        assert_eq!(strict, s_before);
    }

    #[test]
    fn validates_blank_inputs_and_empty_findings() {
        let mut g = gate(true, &["rework"], "h1", &["f1"]);
        let before = g.clone();
        for raw in ["", " ", "\t\n "] {
            blank(ExceptionGate::new(raw, true, &["rework"]), "actor");
            blank(ExceptionGate::new("alex", true, &["rework", raw]), "stage");
            blank(g.block(raw, set(&["f1"])), "content hash");
            blank(g.update_content_hash(raw), "content hash");
            blank(g.block("h2", set(&["f1", raw])), "finding key");
            blank(g.accept_finding("alex", raw, "why"), "finding key");
            blank(g.send_back("alex", raw, "why"), "stage");
            refuse_all(&mut g, raw, &BlankInput("actor"), "actor must not be blank");
        }
        let em = "at least one finding key is required";
        bad(g.block("h2", BTreeSet::new()), &EmptyFindings, em);
        assert_eq!(g, before);
    }
}
