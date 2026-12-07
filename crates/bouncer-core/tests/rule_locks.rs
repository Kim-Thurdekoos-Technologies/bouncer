//! Integration tests for hash-bound rule locks and out-of-band tamper detection.

#![allow(
    clippy::unwrap_used,
    reason = "test fixtures use valid static rule-lock values and should fail loudly if broken"
)]

mod checking_core {
    use std::collections::{BTreeMap, BTreeSet};

    use bouncer_core::rule_locks::{
        ArtifactId, ContentHash, HashMismatch, RuleLock as L, RuleLockError as E,
        RuleLockVerdict as V,
    };

    const T1: &str = "2026-12-07T12:00:00Z";
    const T2: &str = "2026-12-07T13:00:00Z";

    fn id(raw: &str) -> ArtifactId {
        ArtifactId::new(raw).unwrap()
    }

    fn hash(raw: &str) -> ContentHash {
        ContentHash::new(raw).unwrap()
    }

    fn map(pairs: &[(&str, &str)]) -> BTreeMap<ArtifactId, ContentHash> {
        pairs.iter().map(|(k, v)| (id(k), hash(v))).collect()
    }

    fn tampered(version: u64, missing: &[&str], altered: &[(&str, &str, &str)]) -> V {
        let missing = missing.iter().map(|n| id(n)).collect::<BTreeSet<_>>();
        let altered = altered
            .iter()
            .map(|(n, e, a)| {
                let m = HashMismatch {
                    expected: hash(e),
                    actual: hash(a),
                };
                (id(n), m)
            })
            .collect();
        V::BlockedTampered {
            version,
            missing,
            altered,
        }
    }

    fn assert_lock(l: &L, ver: u64, actor: &str, ts: &str, m: &BTreeMap<ArtifactId, ContentHash>) {
        assert_eq!((l.version(), l.actor(), l.confirmed_at()), (ver, actor, ts));
        assert_eq!(l.artifacts(), m);
    }

    #[test]
    fn locks_rules_with_content_hashes() {
        let m1 = map(&[("rubric", "h1"), ("policy", "h2")]);
        let l1 = L::confirm(None, "mia", T1, m1.clone()).unwrap();
        assert_lock(&l1, 1, "mia", T1, &m1);
        let keys: Vec<&str> = l1.artifacts().keys().map(ArtifactId::as_str).collect();
        assert_eq!(keys, vec!["policy", "rubric"]);
        assert_eq!(L::check_transition(Some(&l1), &m1), V::Clear { version: 1 });

        let m2 = map(&[("policy", "h3"), ("rubric", "h1")]);
        let l2 = L::confirm(Some(&l1), "alex", T2, m2.clone()).unwrap();
        assert_lock(&l2, 2, "alex", T2, &m2);
        assert_eq!(L::check_transition(Some(&l2), &m2), V::Clear { version: 2 });

        assert_eq!(id("policy").as_str(), "policy");
        assert_eq!(id("policy").to_string(), "policy");
        assert_eq!(hash("h2").as_str(), "h2");
        assert_eq!(hash("h2").to_string(), "h2");
    }

    #[test]
    fn blocks_work_before_rule_lock() {
        assert_eq!(L::check_transition(None, &map(&[])), V::BlockedNotLocked);
        let one = map(&[("policy", "h1")]);
        assert_eq!(L::check_transition(None, &one), V::BlockedNotLocked);
    }

    #[test]
    fn detects_out_of_band_rule_tamper() {
        let locked = map(&[("policy", "h1"), ("rubric", "h2"), ("checklist", "h3")]);
        let lock = L::confirm(None, "mia", T1, locked).unwrap();
        let check = |obs, exp| assert_eq!(L::check_transition(Some(&lock), &map(obs)), exp);

        check(
            &[("policy", "h1"), ("checklist", "h3")],
            tampered(1, &["rubric"], &[]),
        );
        check(
            &[("policy", "hz"), ("rubric", "hy"), ("checklist", "h3")],
            tampered(1, &[], &[("policy", "h1", "hz"), ("rubric", "h2", "hy")]),
        );
        check(
            &[("policy", "hz")],
            tampered(1, &["checklist", "rubric"], &[("policy", "h1", "hz")]),
        );
        check(&[], tampered(1, &["checklist", "policy", "rubric"], &[]));
    }

    #[test]
    fn ignores_unlocked_artifacts_and_detects_exact_hash_edges() {
        let l1 = L::confirm(None, "mia", T1, map(&[("policy", "h1")])).unwrap();
        let l2 = L::confirm(Some(&l1), "mia", T2, map(&[("policy", "h2")])).unwrap();
        let check = |obs, exp| assert_eq!(L::check_transition(Some(&l2), &map(obs)), exp);

        check(
            &[("policy", "h2"), ("notes", "hx")],
            V::Clear { version: 2 },
        );
        check(
            &[("policy", "h2 ")],
            tampered(2, &[], &[("policy", "h2", "h2 ")]),
        );
        check(&[("notes", "hx")], tampered(2, &["policy"], &[]));
    }

    #[test]
    fn rejects_invalid_inputs_and_formats_all_errors() {
        for raw in ["", " ", "\t\n "] {
            assert_eq!(ArtifactId::new(raw), Err(E::BlankArtifactId));
            assert_eq!(ContentHash::new(raw), Err(E::BlankContentHash));
        }
        let empty_msg = "at least one protected artifact must be supplied";
        for (err, msg) in [
            (E::BlankArtifactId, "artifact ID must not be blank"),
            (E::BlankContentHash, "content hash must not be blank"),
            (E::BlankActor, "actor must not be blank"),
            (E::BlankTimestamp, "timestamp must not be blank"),
            (E::EmptyArtifactSet, empty_msg),
            (E::ZeroVersion, "restored lock version must be at least 1"),
            (E::VersionOverflow, "active lock version overflow"),
        ] {
            assert_eq!(err.to_string(), msg);
        }

        let v = map(&[("policy", "h1")]);
        let l1 = L::confirm(None, "mia", T1, v.clone()).unwrap();
        let p = Some(&l1);
        for (res, err) in [
            (L::confirm(None, " \t ", T1, v.clone()), E::BlankActor),
            (L::confirm(None, "mia", "\n ", v.clone()), E::BlankTimestamp),
            (L::confirm(None, "mia", T1, map(&[])), E::EmptyArtifactSet),
            (L::confirm(p, "", T2, v.clone()), E::BlankActor),
            (L::confirm(p, "alex", "", v), E::BlankTimestamp),
            (L::confirm(p, "alex", T2, map(&[])), E::EmptyArtifactSet),
        ] {
            assert_eq!(res, Err(err));
        }
    }

    #[test]
    fn restore_validates_inputs_and_confirm_guards_version_overflow() {
        let v = map(&[("policy", "h1")]);
        for (res, err) in [
            (L::restore(0, "mia", T1, v.clone()), E::ZeroVersion),
            (L::restore(3, " ", T1, v.clone()), E::BlankActor),
            (L::restore(3, "mia", "", v.clone()), E::BlankTimestamp),
            (L::restore(3, "mia", T1, map(&[])), E::EmptyArtifactSet),
        ] {
            assert_eq!(res, Err(err));
        }

        let maxed = L::restore(u64::MAX, "mia", T1, v.clone()).unwrap();
        assert_lock(&maxed, u64::MAX, "mia", T1, &v);
        let clear = V::Clear { version: u64::MAX };
        assert_eq!(L::check_transition(Some(&maxed), &v), clear);
        let overflow = L::confirm(Some(&maxed), "alex", T2, v);
        assert_eq!(overflow, Err(E::VersionOverflow));
    }
}
