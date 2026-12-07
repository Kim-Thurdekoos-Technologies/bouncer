//! Integration tests for failure routing and consecutive-repeat stops.

#![allow(
    clippy::unwrap_used,
    reason = "test fixtures use valid static inputs and should fail loudly if broken"
)]

mod checking_core {
    use std::collections::BTreeSet;
    use std::fmt::Debug;

    use bouncer_core::failure_routing::{
        CheckOutcome, FailureRouter, FailureRoutingError as Err, FailureRoutingPolicy as Policy,
        HoldReason, RoutingDecision,
    };

    fn set(items: &[&str]) -> BTreeSet<String> {
        items.iter().map(|item| (*item).to_owned()).collect()
    }

    fn fail(rt: &mut FailureRouter, part: &str, keys: &[&str]) -> RoutingDecision {
        rt.route(part, CheckOutcome::Failed(set(keys))).unwrap()
    }

    fn pass(rt: &mut FailureRouter, part: &str) -> RoutingDecision {
        rt.route(part, CheckOutcome::Passed).unwrap()
    }

    fn ret(part: &str, findings: &[&str]) -> RoutingDecision {
        RoutingDecision::Return {
            part: part.into(),
            rework_stage: "rework".into(),
            findings: set(findings),
        }
    }

    fn hold(part: &str, findings: &[&str], repeated: &[&str]) -> RoutingDecision {
        RoutingDecision::Hold {
            part: part.into(),
            owner: "alex".into(),
            clearing_actions: set(&["accept", "retry", "send_back"]),
            findings: set(findings),
            reason: HoldReason::RepeatedFindings(set(repeated)),
        }
    }

    fn rep_policy() -> Policy {
        Policy::repeatable("rework", "alex", ["send_back", "retry", "accept"]).unwrap()
    }

    fn bad<T: Debug>(res: Result<T, Err>, want: Err, msg: &str) {
        let err = res.unwrap_err();
        assert_eq!(err, want);
        assert_eq!(err.to_string(), msg);
    }

    #[test]
    fn returns_part_on_first_failure() {
        let mut rt = FailureRouter::new(rep_policy());
        assert_eq!(rt.previous_findings("p1"), None);
        assert_eq!(pass(&mut rt, "p1"), RoutingDecision::Clear);
        assert_eq!(fail(&mut rt, "p1", &["r1:a"]), ret("p1", &["r1:a"]));
        assert_eq!(rt.previous_findings("p1"), Some(&set(&["r1:a"])));
    }

    #[test]
    fn holds_part_on_consecutive_repeat_finding() {
        let mut rt = FailureRouter::new(rep_policy());
        assert_eq!(fail(&mut rt, "p1", &["k1", "k2"]), ret("p1", &["k1", "k2"]));
        let second = fail(&mut rt, "p1", &["k2", "k3"]);
        assert_eq!(second, hold("p1", &["k2", "k3"], &["k2"]));
        assert_eq!(fail(&mut rt, "p1", &["k3"]), hold("p1", &["k3"], &["k3"]));
    }

    #[test]
    fn clears_repeat_memory_and_honors_immediate_stop() {
        let mut rep = FailureRouter::new(rep_policy());
        assert_eq!(fail(&mut rep, "p1", &["k1"]), ret("p1", &["k1"]));
        assert_eq!(pass(&mut rep, "p1"), RoutingDecision::Clear);
        assert_eq!(rep.previous_findings("p1"), None);
        assert_eq!(fail(&mut rep, "p1", &["k1"]), ret("p1", &["k1"]));
        assert_eq!(fail(&mut rep, "p1", &["k1"]), hold("p1", &["k1"], &["k1"]));

        let policy = Policy::immediate_stop("jordan", ["go_on", "retry"]).unwrap();
        assert_eq!((policy.rework_stage(), policy.owner()), (None, "jordan"));
        let mut stop = FailureRouter::new(policy);
        let held = RoutingDecision::Hold {
            part: "p1".into(),
            owner: "jordan".into(),
            clearing_actions: set(&["go_on", "retry"]),
            findings: set(&["gate_1"]),
            reason: HoldReason::ImmediateStop,
        };
        assert_eq!(fail(&mut stop, "p1", &["gate_1"]), held);
        assert_eq!(stop.previous_findings("p1"), None);
        assert_eq!(pass(&mut stop, "p1"), RoutingDecision::Clear);
        assert_eq!(fail(&mut stop, "p1", &["gate_1"]), held);
    }

    #[test]
    fn isolates_parts_and_compares_only_immediately_preceding_run() {
        let mut rt = FailureRouter::new(rep_policy());
        assert_eq!(fail(&mut rt, "p1", &["k1"]), ret("p1", &["k1"]));
        assert_eq!(fail(&mut rt, "p2", &["k1"]), ret("p2", &["k1"]));
        assert_eq!(pass(&mut rt, "p2"), RoutingDecision::Clear);
        assert_eq!(rt.previous_findings("p1"), Some(&set(&["k1"])));
        assert_eq!(fail(&mut rt, "p1", &["k1"]), hold("p1", &["k1"], &["k1"]));

        for key in ["k1", "k2", "k1"] {
            assert_eq!(fail(&mut rt, "p2", &[key]), ret("p2", &[key]));
        }
        assert_eq!(fail(&mut rt, "p2", &["k1"]), hold("p2", &["k1"], &["k1"]));
    }

    #[test]
    fn rejects_blank_inputs_empty_sets_and_formats_errors() {
        let mut rt = FailureRouter::new(rep_policy());
        assert_eq!(fail(&mut rt, "p1", &["k1"]), ret("p1", &["k1"]));
        let rep = |st, ow, act: &[&str]| Policy::repeatable(st, ow, act.iter().copied());
        let stop = |ow, act: &[&str]| Policy::immediate_stop(ow, act.iter().copied());

        for raw in ["", " ", "\t\n "] {
            let res = rt.route(raw, CheckOutcome::Passed);
            bad(res, Err::BlankPartId, "part ID must not be blank");
            let res = rep(raw, "alex", &["retry"]);
            bad(res, Err::BlankStageId, "rework stage must not be blank");
            let res = stop(raw, &["retry"]);
            bad(res, Err::BlankOwner, "owner must not be blank");
            let res = rt.route("p1", CheckOutcome::Failed(set(&["k1", raw])));
            bad(res, Err::BlankFindingKey, "finding key must not be blank");
            let res = rep("rework", "alex", &["retry", raw]);
            let msg = "clearing action must not be blank";
            bad(res, Err::BlankClearingAction, msg);
        }

        let res = rt.route("p1", CheckOutcome::Failed(BTreeSet::new()));
        let msg = "at least one finding key is required";
        bad(res, Err::EmptyFindings, msg);
        assert_eq!(rt.previous_findings("p1"), Some(&set(&["k1"])));

        let msg = "at least one clearing action is required";
        bad(rep("rework", "alex", &[]), Err::EmptyClearingActions, msg);
        bad(stop("alex", &[]), Err::EmptyClearingActions, msg);
    }

    #[test]
    fn deduplicates_and_orders_policy_actions_deterministically() {
        let rep = Policy::repeatable("rework", "alex", ["send", "retry", "send"]).unwrap();
        assert_eq!((rep.rework_stage(), rep.owner()), (Some("rework"), "alex"));
        let ordered: Vec<&str> = rep.clearing_actions().iter().map(String::as_str).collect();
        assert_eq!(ordered, vec!["retry", "send"]);
    }
}
