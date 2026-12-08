//! Integration tests for pure idempotent write-key evaluation.

#![allow(
    clippy::unwrap_used,
    reason = "test fixtures use valid static inputs and should fail loudly if broken"
)]

mod workflow_core {
    use std::collections::BTreeMap;

    use bouncer_core::idempotent_writes::{
        RecordedWrite, RetryKey, RetryKeyError as Ke, WriteLedger, WriteOutcome as Wo,
        WriteRefusal as Wr,
    };

    #[derive(Debug, Clone, Copy, PartialEq, Eq)]
    struct Item(&'static str, u32);

    #[derive(Debug, Clone, Copy, PartialEq, Eq)]
    struct Move(&'static str, &'static str);

    type Ledger = WriteLedger<Move, Item>;
    type EvalRes = Result<Wo<Item>, Wr<&'static str>>;

    fn key(raw: &str) -> RetryKey {
        RetryKey::new(raw).unwrap()
    }

    fn rec(payload: Move, outcome: Item) -> RecordedWrite<Move, Item> {
        RecordedWrite { payload, outcome }
    }

    fn check_err(res: EvalRes, want: &Wr<&'static str>, msg: &str) {
        let err = res.unwrap_err();
        assert_eq!((&err, err.to_string().as_str()), (want, msg));
    }

    struct Harness {
        ledger: Ledger,
        state: Item,
        calls: usize,
    }

    impl Harness {
        fn new(ledger: Ledger, state: Item) -> Self {
            Self {
                ledger,
                state,
                calls: 0,
            }
        }

        fn run(&mut self, raw: &str, cmd: Move) -> EvalRes {
            let calls = &mut self.calls;
            self.ledger.evaluate(&mut self.state, raw, cmd, |s, p| {
                *calls += 1;
                (s.0 == p.0)
                    .then(|| {
                        let next = Item(p.1, s.1 + 1);
                        (next, next)
                    })
                    .ok_or("stage mismatch")
            })
        }

        fn check(&self, st: Item, calls: usize, len: usize) {
            assert_eq!((self.state, self.calls), (st, calls));
            assert_eq!((self.ledger.len(), self.ledger.is_empty()), (len, len == 0));
        }
    }

    #[test]
    fn replays_identical_retry_key() {
        let mut h = Harness::new(Ledger::new(), Item("intake", 0));
        h.check(Item("intake", 0), 0, 0);

        let (k1, c1, r1) = (key("req-1"), Move("intake", "review"), Item("review", 1));
        let out1 = h.run("req-1", c1).unwrap();
        assert_eq!(out1, Wo::Applied(r1));
        assert!(!out1.is_replay() && out1.outcome() == &r1);
        assert_eq!((k1.as_str(), k1.to_string().as_str()), ("req-1", "req-1"));
        h.check(r1, 1, 1);
        assert_eq!(h.ledger.get(&k1), Some(&rec(c1, r1)));

        let rep1 = h.run("req-1", c1).unwrap();
        assert_eq!(rep1, Wo::Replayed(r1));
        assert!(rep1.is_replay() && rep1.outcome() == &r1);
        h.check(r1, 1, 1);

        let r2 = Item("done", 2);
        assert_eq!(h.run("req-2", Move("review", "done")), Ok(Wo::Applied(r2)));
        h.check(r2, 2, 2);
        assert_eq!(h.run("req-1", c1), Ok(Wo::Replayed(r1)));
        h.check(r2, 2, 2);
    }

    #[test]
    fn refuses_conflicting_retry_key() {
        let mut h = Harness::new(Ledger::new(), Item("intake", 0));
        let (k1, c1, r1) = (key("req-1"), Move("intake", "review"), Item("review", 1));
        assert_eq!(h.run("req-1", c1), Ok(Wo::Applied(r1)));
        let c2 = Move("review", "done");
        let msg = "retry key 'req-1' was already used with a different payload";
        let conflict = Wr::ConflictingRetryKey(k1.clone());
        check_err(h.run("req-1", c2), &conflict, msg);
        h.check(r1, 1, 1);
        assert_eq!(h.ledger.get(&k1), Some(&rec(c1, r1)));
        check_err(h.run("req-1", Move("other", "done")), &conflict, msg);
        h.check(r1, 1, 1);
        assert_eq!(h.run("req-1", c1), Ok(Wo::Replayed(r1)));
        assert_eq!(h.run("req-2", c2), Ok(Wo::Applied(Item("done", 2))));
        h.check(Item("done", 2), 2, 2);
    }

    #[test]
    fn refusal_does_not_consume_retry_key() {
        let mut h = Harness::new(Ledger::new(), Item("intake", 0));
        let (k3, bad) = (key("req-3"), Move("review", "done"));
        let refused = Wr::CommandRefused("stage mismatch");
        let msg = "command refused: stage mismatch";
        check_err(h.run("req-3", bad), &refused, msg);
        h.check(Item("intake", 0), 1, 0);
        assert_eq!(h.ledger.get(&k3), None);
        check_err(h.run("req-3", bad), &refused, msg);
        h.check(Item("intake", 0), 2, 0);
        let (good, r1) = (Move("intake", "review"), Item("review", 1));
        assert_eq!(h.run("req-3", good), Ok(Wo::Applied(r1)));
        h.check(r1, 3, 1);
        assert_eq!(h.ledger.get(&k3), Some(&rec(good, r1)));
        assert_eq!(h.run("req-3", good), Ok(Wo::Replayed(r1)));
        assert_eq!(h.run("req-3", bad), Err(Wr::ConflictingRetryKey(k3)));
        h.check(r1, 3, 1);
        let err3 = h.run("req-4", Move("intake", "done")).unwrap_err();
        assert_eq!(err3, Wr::CommandRefused("stage mismatch"));
        assert_eq!((h.ledger.len(), h.ledger.get(&key("req-4"))), (1, None));
    }

    #[test]
    fn rejects_blank_and_invalid_retry_keys_without_mutation() {
        let mut h = Harness::new(Ledger::new(), Item("intake", 0));
        let b_msg = "retry key must not be blank";
        let c_msg = "retry key must not contain whitespace or control characters";
        let blank: &[&str] = &["", " ", "\t\n "];
        let bad: &[&str] = &[" req", "req ", "req 1", "req\x00a", "req\x7f1", "req\n1"];
        for (want, msg, keys) in [
            (Ke::Blank, b_msg, blank),
            (Ke::InvalidCharacter, c_msg, bad),
        ] {
            let full = format!("invalid retry key: {msg}");
            let wr = Wr::InvalidRetryKey(want);
            for raw in keys {
                let ke = RetryKey::new(*raw).unwrap_err();
                assert_eq!((ke, ke.to_string().as_str()), (want, msg));
                check_err(h.run(raw, Move("intake", "review")), &wr, &full);
                check_err(h.run(raw, Move("wrong", "done")), &wr, &full);
            }
        }
        h.check(Item("intake", 0), 0, 0);
    }

    #[test]
    fn restores_persisted_records_in_deterministic_order() {
        let empty: Ledger = Ledger::default();
        assert!(empty == Ledger::new() && empty.is_empty());
        let (c_a, c_b) = (Move("intake", "review"), Move("review", "check"));
        let (ra, rb) = (rec(c_a, Item("review", 1)), rec(c_b, Item("check", 2)));
        assert!(ra.matches_payload(&c_a) && !ra.matches_payload(&c_b));
        let map = BTreeMap::from([(key("req-b"), rb), (key("req-a"), ra)]);
        let mut h = Harness::new(Ledger::from_records(map), Item("check", 2));
        let keys: Vec<&str> = h.ledger.records().keys().map(RetryKey::as_str).collect();
        assert_eq!(keys, vec!["req-a", "req-b"]);
        h.check(Item("check", 2), 0, 2);
        assert_eq!(h.run("req-a", c_a), Ok(Wo::Replayed(Item("review", 1))));
        h.check(Item("check", 2), 0, 2);
        let done = Move("check", "done");
        assert_eq!(h.run("req-c", done), Ok(Wo::Applied(Item("done", 3))));
        h.check(Item("done", 3), 1, 3);
    }
}
