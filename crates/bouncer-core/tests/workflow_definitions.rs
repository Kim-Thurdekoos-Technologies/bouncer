//! Integration tests for pure versioned workflow definitions and permanent version pinning.

#![allow(clippy::unwrap_used, reason = "test fixtures use valid static inputs")]

mod workflow_core {
    use bouncer_core::workflow_definitions::WorkflowError::*;
    use bouncer_core::workflow_definitions::{
        Stage, Step, StepMark as M, Transition as T, WorkflowCatalog as Cat,
        WorkflowDefinition as Def,
    };

    fn st(name: &str, steps: &[(&str, M, &str, &str)], trs: &[(&str, Option<&str>)]) -> Stage {
        let steps = steps
            .iter()
            .map(|&(id, mark, a, p)| Step {
                id: id.into(),
                mark,
                actor: a.into(),
                purpose: p.into(),
            })
            .collect();
        let transitions = trs
            .iter()
            .map(|&(c, t)| T {
                choice: c.into(),
                target: t.map(Into::into),
            })
            .collect();
        Stage {
            name: name.into(),
            steps,
            transitions,
        }
    }

    fn one(name: &str, id: &str, trs: &[(&str, Option<&str>)]) -> Stage {
        st(name, &[(id, M::Required, "runner", "work")], trs)
    }

    #[test]
    fn loads_valid_definition() {
        let a = ("init", M::Setup, "runner", "prereqs");
        let b = ("core", M::Required, "checker", "rules");
        let s1 = &[("extra", M::Optional, "inspector", "audit")];
        let s2 = &[("sign", M::Required, "owner", "signoff")];
        let t0 = &[("advance", Some("verify")), ("skip", Some("done"))];
        let t1 = &[("rework", Some("intake")), ("approve", Some("done"))];
        let stages = vec![
            st("intake", &[a, b], t0),
            st("verify", s1, t1),
            st("done", s2, &[("approve", None)]),
        ];
        let def = Def::load("release", 2, stages.clone()).unwrap();
        assert_eq!((def.name(), def.version()), ("release", 2));
        assert_eq!(def.stages(), stages.as_slice());
        assert_eq!(def.stage("verify"), Some(&stages[1]));
        assert_eq!(def.stage("missing"), None);
        let rev = vec![one("done", "s2", &[]), one("intake", "s1", &[])];
        let alt = Def::load("release", 1, rev).unwrap();
        assert!(alt.stages().iter().map(|x| &x.name).eq(["done", "intake"]));
    }

    #[test]
    fn rejects_malformed_definition() {
        let to = str::to_owned;
        let o1 = |n, id| one(n, id, &[]);
        let t1 = |x| vec![one("a", "s1", x)];
        let k1 = |i, m, ac, p| vec![st("a", &[(i, m, ac, p)], &[])];
        let u1 = |z| one("a", "s1", &[("g", Some(z))]);
        let blank_wf = Err(BlankField("workflow name"));
        for b in ["", "  ", "\t\n"] {
            assert_eq!(Def::load(b, 1, vec![o1("a", "s1")]), blank_wf);
        }
        assert_eq!(Def::load("f", 0, vec![o1("a", "s1")]), Err(ZeroVersion));
        assert_eq!(Def::load("f", 1, vec![]), Err(EmptyStages));
        let dup_k = &[("d", M::Setup, "r", "p"), ("d", M::Required, "r", "q")];
        let dup_c = t1(&[("g", None), ("g", Some("a"))]);
        let dup_s = vec![o1("a", "s1"), o1("a", "s2")];
        for (stages, want) in [
            (vec![o1("", "s1")], MissingStageName(0)),
            (vec![o1("a", "s1"), o1(" \t ", "s2")], MissingStageName(1)),
            (dup_s, DuplicateStageName(to("a"))),
            (vec![st("a", &[], &[])], EmptyStageSteps(to("a"))),
            (k1(" ", M::Setup, "r", "p"), BlankField("step ID")),
            (vec![st("a", dup_k, &[])], DuplicateStepId(to("d"))),
            (vec![o1("a", "x"), o1("b", "x")], DuplicateStepId(to("x"))),
            (k1("k", M::Required, " \n", "p"), BlankField("step actor")),
            (k1("k", M::Optional, "r", " \t"), BlankField("step purpose")),
            (t1(&[(" ", None)]), BlankField("transition choice")),
            (dup_c, DuplicateTransitionChoice(to("a"), to("g"))),
            (vec![u1("z")], UnknownTransitionTarget(to("a"), to("z"))),
            (vec![u1(" ")], UnknownTransitionTarget(to("a"), to(" "))),
        ] {
            assert_eq!(Def::load("f", 1, stages), Err(want));
        }
        let mm = vec![u1("z"), o1("b", "s1")];
        let want = Err(DuplicateStepId(to("s1")));
        assert_eq!(Def::load("f", 1, mm.clone()), want);
        assert_eq!(Def::load("f", 1, mm), want);
        let m_dc = "duplicate choice 'g' in 'a'";
        let m_ut = "unknown target 'g' in 'a'";
        for (err, msg) in [
            (BlankField("id"), "id must not be blank"),
            (ZeroVersion, "workflow version must be >= 1"),
            (EmptyStages, "workflow has no stages"),
            (MissingStageName(1), "stage 1 name must not be blank"),
            (DuplicateStageName(to("a")), "duplicate stage name 'a'"),
            (EmptyStageSteps(to("a")), "stage 'a' has no steps"),
            (DuplicateStepId(to("x")), "duplicate step ID 'x'"),
            (DuplicateTransitionChoice(to("a"), to("g")), m_dc),
            (UnknownTransitionTarget(to("a"), to("g")), m_ut),
            (NonMonotonicVersion(to("f"), 1, 2), "workflow 'f' v1 <= v2"),
            (UnknownWorkflow(to("m")), "unknown workflow 'm'"),
            (ItemAlreadyPinned(to("i1")), "item 'i1' is already pinned"),
        ] {
            assert_eq!(err.to_string(), msg);
        }
    }

    #[test]
    fn pins_open_item_to_starting_version() {
        let s = str::to_owned;
        let mut cat = Cat::default();
        assert_eq!((cat.latest("flow"), cat.get("flow", 1)), (None, None));
        assert_eq!(cat.definition_for_item("i1"), None);
        let rev = |v, a, ca, b, cb| {
            let stg = vec![one(a, "k1", &[(ca, Some(b))]), one(b, "k2", &[(cb, None)])];
            Def::load("flow", v, stg).unwrap()
        };
        let v1 = rev(1, "triage", "accept_original", "close", "done_v1");
        let v2 = rev(2, "inspect", "approve_v2", "audit", "done_v2");
        cat.publish(v1.clone()).unwrap();
        assert_eq!(cat.pin_item("i1", "flow"), Ok(&v1));
        cat.publish(v2.clone()).unwrap();
        assert_eq!(cat.pin_item("i2", "flow"), Ok(&v2));
        assert_eq!(cat.latest("flow"), Some(&v2));
        let got = (cat.get("flow", 1), cat.get("flow", 2), cat.get("flow", 3));
        assert_eq!(got, (Some(&v1), Some(&v2), None));
        let chk = |id, want, absent, stg, ch| {
            let d = cat.definition_for_item(id).unwrap();
            assert_eq!((d, d.stage(absent)), (want, None));
            assert_eq!(d.stage(stg).unwrap().transitions[0].choice, ch);
        };
        chk("i1", &v1, "inspect", "triage", "accept_original");
        chk("i2", &v2, "triage", "inspect", "approve_v2");
        for (v, n) in [(v2.clone(), 2), (v1.clone(), 1)] {
            assert_eq!(cat.publish(v), Err(NonMonotonicVersion(s("flow"), n, 2)));
        }
        for (id, wf, want) in [
            ("i1", "flow", ItemAlreadyPinned(s("i1"))),
            (" \t ", "flow", BlankField("item ID")),
            ("i3", "missing", UnknownWorkflow(s("missing"))),
        ] {
            assert_eq!(cat.pin_item(id, wf), Err(want));
        }
        assert_eq!(cat.definition_for_item("i3"), None);
        let other = Def::load("audit", 1, vec![one("check", "c1", &[("ok", None)])]).unwrap();
        cat.publish(other.clone()).unwrap();
        assert_eq!(cat.pin_item("i3", "audit"), Ok(&other));
        assert_eq!(cat.definition_for_item("i3"), Some(&other));
        assert_eq!(cat.definition_for_item("i1"), Some(&v1));
    }
}
