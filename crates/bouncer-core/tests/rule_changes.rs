//! Integration tests for versioned rule changes, reconfirmation, and stale check results.

#![allow(
    clippy::unwrap_used,
    reason = "test fixtures use valid static rule-change inputs and should fail loudly if broken"
)]

mod checking_core {
    use std::collections::BTreeMap;
    use std::fmt;

    use bouncer_core::rule_changes::{
        ChangeError::{self as E, *},
        ReworkMode::{Recheck, Rewrite},
        RuleChange,
        RuleState::{AwaitingReconfirmation as Awaiting, Confirmed},
        StalenessReport, VersionedRules as VR,
    };
    use bouncer_core::rule_locks::{ArtifactId, ContentHash, RuleLock, RuleLockError as LE};

    const T1: &str = "2026-12-07T12:00:00Z";
    const T2: &str = "2026-12-07T13:00:00Z";
    const T3: &str = "2026-12-07T14:00:00Z";

    fn map(pairs: &[(&str, &str)]) -> BTreeMap<ArtifactId, ContentHash> {
        let f =
            |(k, v): &(&str, &str)| (ArtifactId::new(*k).unwrap(), ContentHash::new(*v).unwrap());
        pairs.iter().map(f).collect()
    }

    fn lock(ver: u64) -> RuleLock {
        RuleLock::restore(ver, "mia", T1, map(&[("policy", "h1"), ("limits", "h2")])).unwrap()
    }

    fn rules() -> VR {
        VR::new(lock(1), ["policy", "limits"]).unwrap()
    }

    fn res(pairs: &[(&str, u64)]) -> BTreeMap<String, u64> {
        pairs.iter().map(|(k, v)| ((*k).into(), *v)).collect()
    }

    fn stale(r: &VR, xs: &[(&str, u64)], ver: u64, cur: &[(&str, u64)], old: &[(&str, u64)]) {
        let want = StalenessReport {
            active_version: ver,
            current: res(cur),
            stale: res(old),
        };
        assert_eq!(r.mark_stale(&res(xs)).unwrap(), want);
    }

    fn chg(from_version: u64, actor: &str, target: &str, reason: &str) -> RuleChange {
        RuleChange {
            from_version,
            actor: actor.into(),
            target: target.into(),
            reason: reason.into(),
        }
    }

    fn bad<T: fmt::Debug>(got: Result<T, E>, want: E, msg: &str) {
        let err = got.unwrap_err();
        assert_eq!((err.to_string().as_str(), err), (msg, want));
    }

    #[test]
    fn opens_reasoned_rule_change() {
        let mut r = rules();
        assert_eq!((r.state(), r.active_lock().version()), (&Confirmed, 1));
        let m_why = "reason must not be blank";
        for b in ["", " ", "\t\n "] {
            bad(r.open_change("mia", "policy", b), BlankReason, m_why);
            assert_eq!(r.state(), &Confirmed);
        }
        let g = r.open_change("mia", "charter", "scope");
        let m_und = "target 'charter' is not declared changeable";
        bad(g, UndeclaredTarget("charter".into()), m_und);
        assert_eq!(r.state(), &Confirmed);
        let want = chg(1, "mia", "policy", "tighten wording");
        let opened = r.open_change("mia", "policy", "tighten wording").unwrap();
        assert_eq!((opened, r.state()), (want.clone(), &Awaiting(want)));
    }

    #[test]
    fn marks_older_check_results_stale() {
        let mut r = rules();
        let (a1, b1, a2, b3) = (("a:lint", 1), ("b:cap", 1), ("a:lint2", 2), ("b:cap3", 3));
        stale(&r, &[b1, a1], 1, &[a1, b1], &[]);
        r.open_change("mia", "policy", "update rule").unwrap();
        let m2 = map(&[("policy", "h3")]);
        let rec2 = r.reconfirm("alex", T2, m2, Recheck).unwrap();
        assert_eq!((rec2.lock.version(), r.active_lock().version()), (2, 2));
        assert_eq!(r.state(), &Confirmed);
        stale(&r, &[b1, a2, a1], 2, &[a2], &[a1, b1]);
        r.open_change("mia", "limits", "raise cap").unwrap();
        let m3 = map(&[("limits", "h4")]);
        r.reconfirm("mia", T3, m3, Rewrite).unwrap();
        assert_eq!(r.active_lock().version(), 3);
        stale(&r, &[a1, b1, a2, b3], 3, &[b3], &[a1, b1, a2]);
    }

    #[test]
    fn records_recheck_or_rewrite_choice() {
        let mut r = rules();
        assert_eq!(r.history(), []);
        let (p1, m2) = (chg(1, "mia", "policy", "clarify"), map(&[("policy", "h3")]));
        r.open_change("mia", "policy", "clarify").unwrap();
        let c1 = r.reconfirm("alex", T2, m2.clone(), Recheck).unwrap();
        assert_eq!((c1.rework_mode, c1.lock.version()), (Recheck, 2));
        assert_eq!((c1.lock.actor(), c1.lock.confirmed_at()), ("alex", T2));
        assert_eq!((&c1.change, c1.lock.artifacts()), (&p1, &m2));
        let (p2, m3) = (chg(2, "alex", "limits", "cap"), map(&[("limits", "h4")]));
        r.open_change("alex", "limits", "cap").unwrap();
        let c2 = r.reconfirm("mia", T3, m3.clone(), Rewrite).unwrap();
        assert_eq!((c2.rework_mode, c2.lock.version()), (Rewrite, 3));
        assert_eq!((&c2.change, c2.lock.artifacts()), (&p2, &m3));
        assert_eq!(r.history(), &[c1, c2]);
        assert_eq!(r.active_lock().artifacts(), &m3);
    }

    #[test]
    fn enforces_boundaries_and_rejects_invalid_inputs() {
        let mut r = VR::new(lock(1), ["policy", "limits", "policy"]).unwrap();
        let targets: Vec<&str> = r.changeable_targets().iter().map(String::as_str).collect();
        assert_eq!(targets, vec!["limits", "policy"]);
        let m2 = map(&[("policy", "h3")]);
        let g = r.reconfirm("alex", T2, m2.clone(), Recheck);
        bad(g, NoPendingChange, "no rule change open for reconfirmation");
        let p1 = chg(1, "mia", "policy", "first");
        r.open_change("mia", "policy", "first").unwrap();
        let m_dup = "rule change already open for reconfirmation";
        let g = r.open_change("alex", "limits", "second");
        bad(g, ChangeAlreadyOpen, m_dup);
        let g = r.reconfirm(" ", T2, m2.clone(), Recheck);
        bad(g, Lock(LE::BlankActor), "actor must not be blank");
        assert_eq!((r.state(), r.active_lock().version()), (&Awaiting(p1), 1));
        assert_eq!(r.history(), []);
        let mut mr = VR::new(lock(u64::MAX), ["policy"]).unwrap();
        mr.open_change("mia", "policy", "bump").unwrap();
        let g = mr.reconfirm("alex", T2, m2, Recheck);
        bad(g, Lock(LE::VersionOverflow), "active lock version overflow");
        assert!(matches!(mr.state(), Awaiting(_)));
        let g = r.mark_stale(&res(&[("ok", 1), ("a", 2)]));
        let m_fut = "result version 2 exceeds active 1";
        bad(g, FutureResultVersion(2, 1), m_fut);
        stale(&r, &[], 1, &[], &[]);
        let m_e = "at least one changeable target is required";
        let m_z = "check result version must be at least 1";
        bad(VR::new(lock(1), [""; 0]), EmptyTargetSet, m_e);
        let g = r.mark_stale(&res(&[("ok", 1), ("z", 0)]));
        bad(g, ZeroRuleVersion, m_z);
        let tm = "target must not be blank";
        let rm = "result ID must not be blank";
        let am = "actor must not be blank";
        for b in ["", " ", "\t\n "] {
            bad(VR::new(lock(1), ["policy", b]), BlankTarget, tm);
            bad(r.mark_stale(&res(&[("ok", 1), (b, 1)])), BlankResultId, rm);
            bad(r.open_change(b, "policy", "why"), BlankActor, am);
            bad(r.open_change("mia", b, "why"), BlankTarget, tm);
        }
    }
}
