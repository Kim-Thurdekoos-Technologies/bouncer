//! Integration tests for opening and querying an embedded in-memory SQLite store.

#![allow(
    clippy::unwrap_used,
    reason = "smoke tests operate on static SQL fixtures and should fail loudly if broken"
)]

mod bouncer_store {
    use bouncer_store::{Store, StoreError};

    fn assert_sql_err(err: &StoreError, expected_sql: &str, expected_detail: &str) {
        assert_eq!(
            err,
            &StoreError::Sql {
                sql: expected_sql.to_owned(),
                detail: expected_detail.to_owned(),
            }
        );
    }

    fn assert_rejects_blank_and_nul(store: &Store) {
        for blank in ["", " ", "\t\n "] {
            assert_eq!(store.execute(blank).unwrap_err(), StoreError::EmptySql);
            assert_eq!(store.query_text(blank).unwrap_err(), StoreError::EmptySql);
        }
        assert_eq!(
            StoreError::EmptySql.to_string(),
            "SQL statement must not be blank"
        );

        let nul_detail = "SQL statement must not contain NUL bytes";
        let nul_exec = "INSERT INTO notes (id, body) VALUES (4, 'four')\0INVALID";
        assert_sql_err(&store.execute(nul_exec).unwrap_err(), nul_exec, nul_detail);

        let nul_query = "SELECT body FROM notes WHERE id = 1\0INVALID";
        assert_sql_err(
            &store.query_text(nul_query).unwrap_err(),
            nul_query,
            nul_detail,
        );
    }

    fn assert_rejects_invalid_query_shapes(store: &Store) {
        assert_sql_err(
            &store.query_text("SELECT 'a', 'b'").unwrap_err(),
            "SELECT 'a', 'b'",
            "expected 1 result column, got 2",
        );

        let ddl = "CREATE TABLE unused (body TEXT)";
        assert_sql_err(
            &store.query_text(ddl).unwrap_err(),
            ddl,
            "expected 1 result column, got 0",
        );
        let still_missing = store.query_text("SELECT body FROM unused").unwrap_err();
        assert!(matches!(
            &still_missing,
            StoreError::Sql { detail, .. } if detail.contains("unused")
        ));

        let wrong_type = store.query_text("SELECT 42").unwrap_err();
        assert!(matches!(wrong_type, StoreError::Sql { .. }));
    }

    #[test]
    fn opens_in_memory_sqlite() {
        let store = Store::open_in_memory().unwrap();

        let versions = store.query_text("SELECT sqlite_version()").unwrap();
        assert_eq!(versions.len(), 1);
        let parts: Vec<&str> = versions[0].split('.').collect();
        assert_eq!(parts.len(), 3);
        assert_eq!(parts[0], "3");
        assert!(parts.iter().all(|part| part.parse::<u32>().is_ok()));

        assert_eq!(
            store
                .execute("CREATE TABLE notes (id INTEGER PRIMARY KEY, body TEXT NOT NULL)")
                .unwrap(),
            0
        );
        assert_eq!(
            store
                .execute("INSERT INTO notes (id, body) VALUES (2, 'second')")
                .unwrap(),
            1
        );
        assert_eq!(
            store
                .execute("INSERT INTO notes (id, body) VALUES (1, 'first')")
                .unwrap(),
            1
        );
        assert_eq!(
            store
                .execute("UPDATE notes SET body = 'first-updated' WHERE id = 1")
                .unwrap(),
            1
        );

        let bodies = store
            .query_text("SELECT body FROM notes ORDER BY id ASC")
            .unwrap();
        assert_eq!(
            bodies,
            vec!["first-updated".to_owned(), "second".to_owned()]
        );

        let isolated = Store::open_in_memory().unwrap();
        let isolated_err = isolated
            .query_text("SELECT body FROM notes ORDER BY id ASC")
            .unwrap_err();
        assert!(matches!(isolated_err, StoreError::Sql { .. }));
    }

    #[test]
    fn rejects_invalid_sqlite_sql() {
        let store = Store::open_in_memory().unwrap();
        store
            .execute("CREATE TABLE notes (id INTEGER PRIMARY KEY, body TEXT NOT NULL)")
            .unwrap();
        store
            .execute("INSERT INTO notes (id, body) VALUES (1, 'original')")
            .unwrap();

        let syntax_sql = "SELECT FROM WHERE";
        let syntax_err = store.execute(syntax_sql).unwrap_err();
        assert!(matches!(
            &syntax_err,
            StoreError::Sql { sql, detail } if sql == syntax_sql && !detail.is_empty()
        ));
        assert!(syntax_err.to_string().contains(syntax_sql));

        let missing_sql = "SELECT body FROM missing_table";
        let missing_err = store.query_text(missing_sql).unwrap_err();
        assert!(matches!(
            &missing_err,
            StoreError::Sql { sql, detail }
                if sql == missing_sql && detail.contains("missing_table")
        ));
        assert!(missing_err.to_string().contains("missing_table"));

        assert_rejects_blank_and_nul(&store);

        let zero_row_select = "SELECT body FROM notes WHERE id = 999";
        assert_sql_err(
            &store.execute(zero_row_select).unwrap_err(),
            zero_row_select,
            "expected 0 result columns, got 1",
        );

        let update_returning = "UPDATE notes SET body = 'mutated' WHERE id = 1 RETURNING body";
        assert_sql_err(
            &store.execute(update_returning).unwrap_err(),
            update_returning,
            "expected 0 result columns, got 1",
        );

        let batch = "INSERT INTO notes (id, body) VALUES (2, 'two'); \
                     INSERT INTO notes (id, body) VALUES (3, 'three')";
        assert!(matches!(
            store.execute(batch).unwrap_err(),
            StoreError::Sql { .. }
        ));

        assert_eq!(
            store
                .query_text("SELECT body FROM notes ORDER BY id ASC")
                .unwrap(),
            vec!["original".to_owned()]
        );

        assert_rejects_invalid_query_shapes(&store);

        let open_err = StoreError::Open {
            detail: "cannot open".to_owned(),
        };
        assert_eq!(
            open_err.to_string(),
            "failed to open SQLite database: cannot open"
        );
    }
}
