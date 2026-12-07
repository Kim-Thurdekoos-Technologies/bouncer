//! Integration tests for judging supplied results against required measurements.

#![allow(
    clippy::unwrap_used,
    reason = "test fixtures use valid static measurement IDs and should fail loudly if broken"
)]

mod required_measurements {
    use std::collections::{BTreeMap, BTreeSet};

    use bouncer_core::required_measurements::{
        MeasurementId, MeasurementInputError, MeasurementResult, MeasurementVerdict,
        RequiredMeasurements,
    };

    fn id(name: &str) -> MeasurementId {
        MeasurementId::new(name).unwrap()
    }

    fn id_set(names: &[&str]) -> BTreeSet<MeasurementId> {
        names.iter().map(|name| id(name)).collect()
    }

    fn four_required() -> RequiredMeasurements {
        RequiredMeasurements::new(id_set(&["page_count", "type_size", "margins", "header"]))
            .unwrap()
    }

    #[test]
    fn missing_type_size_holds() {
        let required = four_required();
        let results = BTreeMap::from([
            (id("page_count"), MeasurementResult::Passed),
            (id("margins"), MeasurementResult::Passed),
            (id("header"), MeasurementResult::Passed),
            (id("word_count"), MeasurementResult::Passed),
        ]);

        assert_eq!(
            required.judge(&results),
            MeasurementVerdict::Hold {
                missing: id_set(&["type_size"]),
                failed: BTreeSet::new(),
            }
        );
    }

    #[test]
    fn empty_report_names_all() {
        let required = four_required();
        let results = BTreeMap::new();

        assert_eq!(
            required.judge(&results),
            MeasurementVerdict::Hold {
                missing: id_set(&["page_count", "type_size", "margins", "header"]),
                failed: BTreeSet::new(),
            }
        );
    }

    #[test]
    fn unavailable_results_hold() {
        let required = four_required();
        let results = BTreeMap::from([
            (id("page_count"), MeasurementResult::Unavailable),
            (id("type_size"), MeasurementResult::Unavailable),
            (id("margins"), MeasurementResult::Unavailable),
            (id("header"), MeasurementResult::Unavailable),
        ]);

        assert_eq!(
            required.judge(&results),
            MeasurementVerdict::Hold {
                missing: id_set(&["page_count", "type_size", "margins", "header"]),
                failed: BTreeSet::new(),
            }
        );
    }

    #[test]
    fn distinguishes_failed_from_missing() {
        let required = four_required();
        let results = BTreeMap::from([
            (id("page_count"), MeasurementResult::Failed),
            (id("margins"), MeasurementResult::Passed),
            (id("header"), MeasurementResult::Unavailable),
        ]);

        assert_eq!(
            required.judge(&results),
            MeasurementVerdict::Hold {
                missing: id_set(&["type_size", "header"]),
                failed: id_set(&["page_count"]),
            }
        );
    }

    #[test]
    fn failed_limit_holds() {
        let required = four_required();
        let results = BTreeMap::from([
            (id("page_count"), MeasurementResult::Passed),
            (id("type_size"), MeasurementResult::Failed),
            (id("margins"), MeasurementResult::Passed),
            (id("header"), MeasurementResult::Passed),
        ]);

        assert_eq!(
            required.judge(&results),
            MeasurementVerdict::Hold {
                missing: BTreeSet::new(),
                failed: id_set(&["type_size"]),
            }
        );
    }

    #[test]
    fn all_required_pass() {
        let required = four_required();
        let results = BTreeMap::from([
            (id("page_count"), MeasurementResult::Passed),
            (id("type_size"), MeasurementResult::Passed),
            (id("margins"), MeasurementResult::Passed),
            (id("header"), MeasurementResult::Passed),
        ]);

        assert_eq!(required.judge(&results), MeasurementVerdict::Clear);
    }

    #[test]
    fn rejects_empty_required_set() {
        let err = RequiredMeasurements::new(Vec::new()).unwrap_err();
        assert_eq!(err, MeasurementInputError::EmptyRequiredSet);
        assert_eq!(
            err.to_string(),
            "at least one required measurement ID must be supplied"
        );
    }

    #[test]
    fn rejects_blank_measurement_id() {
        for raw in ["", " ", "\t\n "] {
            let err = MeasurementId::new(raw).unwrap_err();
            assert_eq!(err, MeasurementInputError::BlankMeasurementId);
            assert_eq!(err.to_string(), "measurement ID must not be blank");
        }
    }

    #[test]
    fn unrelated_non_passing_results_do_not_hold() {
        let required = RequiredMeasurements::new([id("page_count"), id("type_size")]).unwrap();
        let results = BTreeMap::from([
            (id("page_count"), MeasurementResult::Passed),
            (id("type_size"), MeasurementResult::Passed),
            (id("word_count"), MeasurementResult::Failed),
            (id("footer"), MeasurementResult::Unavailable),
        ]);

        assert_eq!(required.judge(&results), MeasurementVerdict::Clear);
    }

    #[test]
    fn deduplicates_and_orders_required_ids_deterministically() {
        let first = RequiredMeasurements::new([
            id("type_size"),
            id("page_count"),
            id("type_size"),
            id("margins"),
        ])
        .unwrap();
        let second =
            RequiredMeasurements::new([id("margins"), id("page_count"), id("type_size")]).unwrap();

        assert_eq!(first, second);
        let ordered: Vec<&str> = first.ids().iter().map(MeasurementId::as_str).collect();
        assert_eq!(ordered, vec!["margins", "page_count", "type_size"]);
        assert_eq!(id("type_size").to_string(), "type_size");

        let empty = BTreeMap::new();
        assert_eq!(first.judge(&empty), second.judge(&empty));
    }

    #[test]
    fn single_required_measurement_edges() {
        let required = RequiredMeasurements::new([id("page_count")]).unwrap();

        assert_eq!(
            required.judge(&BTreeMap::from([(
                id("page_count"),
                MeasurementResult::Passed
            )])),
            MeasurementVerdict::Clear
        );
        assert_eq!(
            required.judge(&BTreeMap::from([(
                id("page_count"),
                MeasurementResult::Failed
            )])),
            MeasurementVerdict::Hold {
                missing: BTreeSet::new(),
                failed: id_set(&["page_count"]),
            }
        );
        assert_eq!(
            required.judge(&BTreeMap::from([(
                id("page_count"),
                MeasurementResult::Unavailable
            )])),
            MeasurementVerdict::Hold {
                missing: id_set(&["page_count"]),
                failed: BTreeSet::new(),
            }
        );
        assert_eq!(
            required.judge(&BTreeMap::new()),
            MeasurementVerdict::Hold {
                missing: id_set(&["page_count"]),
                failed: BTreeSet::new(),
            }
        );
    }
}
