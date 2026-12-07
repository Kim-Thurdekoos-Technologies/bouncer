//! Integration tests for hash-bound human confirmations.

#![allow(
    clippy::unwrap_used,
    reason = "test fixtures use valid static confirmation inputs and should fail loudly if broken"
)]

mod checking_core {
    use std::collections::BTreeSet;

    use ConfirmationInputError as ErrKind;
    use ConfirmationVerdict::Clear;
    use bouncer_core::human_confirmations::{
        ConfirmationId, ConfirmationInputError, ConfirmationTick, ConfirmationVerdict, ContentHash,
        RequiredConfirmations,
    };

    const ALL: &[&str] = &["output_ok", "owner_ok", "final_ok"];
    const H1: &str = "sha256:rev1";
    const H2: &str = "sha256:rev2";
    const T1: &str = "2026-12-07T10:00:00Z";
    const T2: &str = "2026-12-07T10:05:00Z";

    fn id(name: &str) -> ConfirmationId {
        ConfirmationId::new(name).unwrap()
    }

    fn ids(names: &[&str]) -> BTreeSet<ConfirmationId> {
        names.iter().map(|name| id(name)).collect()
    }

    fn hash(value: &str) -> ContentHash {
        ContentHash::new(value).unwrap()
    }

    fn tick(name: &str, actor: &str, at: &str, digest: &str) -> ConfirmationTick {
        ConfirmationTick::new(id(name), actor, at, hash(digest)).unwrap()
    }

    fn blocked(missing: &[&str], stale: &[&str]) -> ConfirmationVerdict {
        ConfirmationVerdict::Blocked {
            missing: ids(missing),
            stale: ids(stale),
        }
    }

    fn req() -> RequiredConfirmations {
        RequiredConfirmations::new(ids(ALL)).unwrap()
    }

    fn all_three(at: &str, digest: &str) -> Vec<ConfirmationTick> {
        vec![
            tick("output_ok", "owner_a", at, digest),
            tick("owner_ok", "owner_a", at, digest),
            tick("final_ok", "owner_b", at, digest),
        ]
    }

    #[test]
    fn blocks_when_required_confirmation_missing() {
        let (gate, rev1) = (req(), hash(H1));
        let partial = [
            tick("output_ok", "owner_a", T1, H1),
            tick("final_ok", "owner_b", T1, H1),
            tick("extra_ok", "owner_a", T1, H1),
        ];
        assert_eq!(gate.judge(&rev1, &partial), blocked(&["owner_ok"], &[]));
        assert_eq!(gate.judge(&rev1, &[]), blocked(ALL, &[]));
    }

    #[test]
    fn expires_confirmation_on_hash_change() {
        let (gate, rev1, rev2) = (req(), hash(H1), hash(H2));
        let mut ticks = all_three(T1, H1);
        assert_eq!(gate.judge(&rev1, &ticks), Clear);
        assert_eq!(gate.judge(&rev2, &ticks), blocked(&[], ALL));

        ticks.push(tick("output_ok", "owner_a", T2, H2));
        ticks.push(tick("owner_ok", "owner_a", T2, H2));
        assert_eq!(gate.judge(&rev2, &ticks), blocked(&[], &["final_ok"]));
    }

    #[test]
    fn clears_when_all_confirmations_match_hash() {
        let (gate, rev2) = (req(), hash(H2));
        let current = all_three(T2, H2);
        assert_eq!(current[0].confirmation_id(), &id("output_ok"));
        assert_eq!(current[0].actor(), "owner_a");
        assert_eq!(current[0].recorded_at(), T2);
        assert_eq!(current[0].artifact_hash(), &rev2);

        let old = tick("output_ok", "owner_a", T1, H1);
        let mut old_first = vec![old.clone()];
        old_first.extend(current.clone());
        let mut new_first = current;
        new_first.push(old);
        assert_eq!(gate.judge(&rev2, &old_first), Clear);
        assert_eq!(gate.judge(&rev2, &new_first), Clear);
    }

    #[test]
    fn distinguishes_missing_from_stale_and_ignores_unrelated() {
        let (gate, rev2) = (req(), hash(H2));
        let mixed = [
            tick("output_ok", "owner_a", T2, H2),
            tick("owner_ok", "owner_a", T1, H1),
            tick("extra_ok", "owner_b", T1, H1),
        ];
        assert_eq!(
            gate.judge(&rev2, &mixed),
            blocked(&["final_ok"], &["owner_ok"])
        );

        let mut with_extra = all_three(T2, H2);
        with_extra.push(tick("extra_ok", "owner_b", T1, H1));
        assert_eq!(gate.judge(&rev2, &with_extra), Clear);
    }

    #[test]
    fn rejects_blank_inputs_and_empty_required_set() {
        let empty = RequiredConfirmations::new(Vec::new()).unwrap_err();
        assert_eq!(empty, ErrKind::EmptyRequiredSet);
        assert_eq!(
            empty.to_string(),
            "at least one required confirmation ID must be supplied"
        );

        let expected = [
            (
                ErrKind::BlankConfirmationId,
                "confirmation ID must not be blank",
            ),
            (ErrKind::BlankContentHash, "content hash must not be blank"),
            (ErrKind::BlankActor, "actor must not be blank"),
            (ErrKind::BlankTimestamp, "timestamp input must not be blank"),
        ];
        for raw in ["", " ", "\t\n "] {
            let got = [
                ConfirmationId::new(raw).unwrap_err(),
                ContentHash::new(raw).unwrap_err(),
                ConfirmationTick::new(id("a"), raw, T1, hash(H1)).unwrap_err(),
                ConfirmationTick::new(id("a"), "owner_a", raw, hash(H1)).unwrap_err(),
            ];
            for (err, (exp, msg)) in got.into_iter().zip(expected) {
                assert_eq!(err, exp);
                assert_eq!(err.to_string(), msg);
            }
        }
    }

    #[test]
    fn deduplicates_orders_and_checks_single_confirmation_edges() {
        let dup = ["owner_ok", "final_ok", "owner_ok", "output_ok"].map(id);
        let first = RequiredConfirmations::new(dup).unwrap();
        assert_eq!(first, req());
        let ordered: Vec<&str> = first.ids().iter().map(ConfirmationId::as_str).collect();
        assert_eq!(ordered, vec!["final_ok", "output_ok", "owner_ok"]);
        assert_eq!(id("owner_ok").to_string(), "owner_ok");
        assert_eq!(hash(H1).as_str(), H1);
        assert_eq!(hash(H1).to_string(), H1);

        let single = RequiredConfirmations::new([id("only_ok")]).unwrap();
        let (rev1, rev2) = (hash(H1), hash(H2));
        let rev1_tick = [tick("only_ok", "owner_a", T1, H1)];
        assert_eq!(single.judge(&rev1, &[]), blocked(&["only_ok"], &[]));
        assert_eq!(single.judge(&rev1, &rev1_tick), Clear);
        assert_eq!(single.judge(&rev2, &rev1_tick), blocked(&[], &["only_ok"]));
    }
}
