//! Integration tests for optional-step switches and non-bypassable human gates.

#![allow(
    clippy::unwrap_used,
    reason = "test fixtures use valid static inputs and should fail loudly if broken"
)]

mod checking_core {
    use std::fmt;

    use bouncer_core::human_gates::{
        GateError::{self, *},
        GatePlan,
        StepKind::{self, *},
        StepStatus::{self, Active, Overridden, Skipped},
        Switch::{Off, On},
    };

    fn human(assignee: &str, allow_override: bool) -> StepKind {
        HumanDecision {
            assignee: assignee.into(),
            allow_override,
        }
    }

    fn over(actor: &str, reason: &str) -> StepStatus {
        Overridden {
            actor: actor.into(),
            reason: reason.into(),
        }
    }

    fn check_err<T: fmt::Debug>(res: Result<T, GateError>, want: &GateError, msg: &str) {
        let err = res.unwrap_err();
        assert_eq!(&err, want);
        assert_eq!(err.to_string(), msg);
    }

    fn plan() -> GatePlan {
        let steps = [
            ("opt", OptionalAutomatic),
            ("req", RequiredCheck),
            ("setup", Setup),
            ("gate", human("jordan", true)),
            ("locked", human("jordan", false)),
        ];
        GatePlan::new("casey", steps).unwrap()
    }

    #[test]
    fn toggles_optional_automatic_step() {
        let mut p = plan();
        assert_eq!(p.owner(), "casey");
        assert_eq!(p.status("opt"), Some(&Active));

        p.toggle("opt", "casey", Off, "skip run").unwrap();
        assert_eq!(p.status("opt"), Some(&Skipped("skip run".into())));

        p.toggle("opt", "casey", On, "re-enable").unwrap();
        assert_eq!(p.status("opt"), Some(&Active));
    }

    #[test]
    fn refuses_step_switch_bypass_of_human_gate() {
        let mut p = plan();
        for id in ["gate", "req", "setup"] {
            // Two-step bypass attempt: mark optional first, then try to switch off.
            let m_err = CannotMarkOptional(id.into());
            let m_msg = format!("step '{id}' cannot be marked optional");
            check_err(p.mark_optional(id, "casey"), &m_err, &m_msg);

            let s_err = StepSwitchRefused(id.into());
            let s_msg = format!("step '{id}' cannot be toggled");
            for sw in [Off, On] {
                check_err(p.toggle(id, "casey", sw, "bypass"), &s_err, &s_msg);
            }
            assert_eq!(p.status(id), Some(&Active));
        }
        p.mark_optional("opt", "casey").unwrap();
    }

    #[test]
    fn requires_distinct_reasoned_human_override() {
        let mut p = plan();
        // Settled S5-4 rule: even the distinct item owner ("casey") cannot override directly.
        for bad in ["casey", "riley"] {
            let err = NotAssignedPerson("gate".into(), bad.into());
            let msg = format!("'{bad}' is not assigned to human gate 'gate'");
            check_err(p.override_gate("gate", bad, "try"), &err, &msg);
            assert_eq!(p.status("gate"), Some(&Active));
        }

        p.override_gate("gate", "jordan", "verified").unwrap();
        let want = over("jordan", "verified");
        assert_eq!(p.status("gate"), Some(&want));

        let dup = AlreadyOverridden("gate".into());
        let dup_msg = "human gate 'gate' is already overridden";
        check_err(p.override_gate("gate", "jordan", "again"), &dup, dup_msg);
        assert_eq!(p.status("gate"), Some(&want));
    }

    #[test]
    fn refuses_disallowed_and_non_human_overrides() {
        let mut p = plan();
        let locked = OverrideDisallowed("locked".into());
        let msg = "human gate 'locked' does not allow override";
        check_err(p.override_gate("locked", "jordan", "force"), &locked, msg);
        assert_eq!(p.status("locked"), Some(&Active));

        for id in ["opt", "req", "setup"] {
            let err = NotAHumanGate(id.into());
            let err_msg = format!("step '{id}' is not a human gate");
            check_err(p.override_gate(id, "jordan", "wrong"), &err, &err_msg);
            assert_eq!(p.status(id), Some(&Active));
        }

        let mut same = GatePlan::new("casey", [("g", human("casey", true))]).unwrap();
        same.override_gate("g", "casey", "self").unwrap();
        assert_eq!(same.status("g"), Some(&over("casey", "self")));
    }

    #[test]
    fn validates_inputs_plan_and_owner_boundaries() {
        let empty = GatePlan::new("casey", [("", Setup); 0]);
        check_err(empty, &EmptyStepPlan, "at least one step must be declared");
        let dup = [("g", human("jordan", true)), ("g", OptionalAutomatic)];
        let dup_r = GatePlan::new("casey", dup);
        check_err(dup_r, &DuplicateStepId("g".into()), "duplicate step ID 'g'");

        let mut p = plan();
        let a_msg = "actor ID must not be blank";
        let s_msg = "step ID must not be blank";
        let r_msg = "reason must not be blank";
        for b in ["", " ", "\t\n "] {
            check_err(GatePlan::new(b, [("s", Setup)]), &BlankActorId, a_msg);
            let bad_g = GatePlan::new("casey", [("g", human(b, true))]);
            check_err(bad_g, &BlankActorId, a_msg);
            check_err(GatePlan::new("casey", [(b, Setup)]), &BlankStepId, s_msg);
            for (r, want, msg) in [
                (p.toggle("opt", "casey", Off, b), BlankReason, r_msg),
                (p.override_gate("gate", "jordan", b), BlankReason, r_msg),
                (p.toggle(b, "casey", Off, "r"), BlankStepId, s_msg),
                (p.mark_optional(b, "casey"), BlankStepId, s_msg),
                (p.override_gate(b, "jordan", "r"), BlankStepId, s_msg),
                (p.toggle("opt", b, Off, "r"), BlankActorId, a_msg),
                (p.mark_optional("opt", b), BlankActorId, a_msg),
                (p.override_gate("gate", b, "r"), BlankActorId, a_msg),
            ] {
                check_err(r, &want, msg);
            }
        }

        assert_eq!(p.status("none"), None);
        let (m, o) = (UnknownStep("none".into()), NotItemOwner("riley".into()));
        let m_msg = "unknown step ID 'none'";
        let o_msg = "actor 'riley' is not the item owner";
        for (r, want, msg) in [
            (p.toggle("none", "casey", Off, "x"), &m, m_msg),
            (p.mark_optional("none", "casey"), &m, m_msg),
            (p.override_gate("none", "casey", "x"), &m, m_msg),
            (p.toggle("opt", "riley", Off, "x"), &o, o_msg),
            (p.mark_optional("opt", "riley"), &o, o_msg),
        ] {
            check_err(r, want, msg);
        }
        assert_eq!(p.status("opt"), Some(&Active));
        assert_eq!(p.status("gate"), Some(&Active));
    }
}
