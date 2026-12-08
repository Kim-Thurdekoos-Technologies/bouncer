//! Embedded SQLite store for Bouncer.
//!
//! This crate owns Bouncer's embedded SQLite access through the workspace-pinned `rusqlite`
//! dependency with bundled SQLite, so callers run deterministically without a system SQLite
//! library.

use std::fmt;

use rusqlite::Connection;

/// Errors returned by embedded SQLite store operations.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum StoreError {
    /// Opening the embedded SQLite database failed.
    Open {
        /// The underlying SQLite error message.
        detail: String,
    },
    /// A supplied SQL statement was empty or contained only whitespace.
    EmptySql,
    /// Executing or querying a SQL statement failed.
    Sql {
        /// The SQL statement that failed.
        sql: String,
        /// The underlying SQLite error message.
        detail: String,
    },
}

impl fmt::Display for StoreError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::Open { detail } => write!(f, "failed to open SQLite database: {detail}"),
            Self::EmptySql => f.write_str("SQL statement must not be blank"),
            Self::Sql { sql, detail } => {
                write!(f, "SQLite rejected statement `{sql}`: {detail}")
            }
        }
    }
}

impl std::error::Error for StoreError {}

/// An embedded SQLite database handle backed by the workspace-pinned SQLite crate.
///
/// ```
/// use bouncer_store::{Store, StoreError};
///
/// let store = Store::open_in_memory()?;
/// store.execute("CREATE TABLE items (id INTEGER PRIMARY KEY, label TEXT NOT NULL)")?;
/// store.execute("INSERT INTO items (id, label) VALUES (1, 'alpha')")?;
/// assert_eq!(
///     store.query_text("SELECT label FROM items ORDER BY id ASC")?,
///     vec!["alpha".to_owned()]
/// );
/// # Ok::<(), StoreError>(())
/// ```
#[derive(Debug)]
pub struct Store {
    connection: Connection,
}

impl Store {
    /// Opens a fresh, isolated embedded in-memory SQLite database.
    pub fn open_in_memory() -> Result<Self, StoreError> {
        let connection = Connection::open_in_memory().map_err(|err| StoreError::Open {
            detail: err.to_string(),
        })?;
        Ok(Self { connection })
    }

    /// Executes a single non-row-returning SQL statement and returns SQLite's change count.
    ///
    /// For DML statements (`INSERT`, `UPDATE`, `DELETE`), SQLite reports the rows modified by that
    /// statement (`sqlite3_changes()`). Non-DML statements such as `CREATE TABLE` do not reset
    /// `sqlite3_changes()`, so the returned count reflects the connection's most recent DML
    /// statement rather than rows changed by the non-DML statement.
    ///
    /// Rejects blank SQL, interior NUL bytes, malformed SQL, multi-statement batches, and
    /// row-returning statements (including zero-row `SELECT`, `PRAGMA`, and `RETURNING`
    /// statements) before execution with a typed [`StoreError`].
    pub fn execute(&self, sql: &str) -> Result<usize, StoreError> {
        validate_sql(sql)?;
        let mut stmt = self
            .connection
            .prepare(sql)
            .map_err(|err| sql_error(sql, err.to_string()))?;
        let column_count = stmt.column_count();
        if column_count > 0 {
            return Err(sql_error(
                sql,
                format!("expected 0 result columns, got {column_count}"),
            ));
        }
        stmt.execute([])
            .map_err(|err| sql_error(sql, err.to_string()))
    }

    /// Runs a single-column SQL query and collects each row's text value in query order.
    ///
    /// Rejects blank SQL, interior NUL bytes, malformed SQL, multi-statement batches, non-text
    /// column values, and statements that do not return exactly one column with a typed
    /// [`StoreError`].
    pub fn query_text(&self, sql: &str) -> Result<Vec<String>, StoreError> {
        validate_sql(sql)?;
        let mut stmt = self
            .connection
            .prepare(sql)
            .map_err(|err| sql_error(sql, err.to_string()))?;
        let column_count = stmt.column_count();
        if column_count != 1 {
            return Err(sql_error(
                sql,
                format!("expected 1 result column, got {column_count}"),
            ));
        }
        let rows = stmt
            .query_map([], |row| row.get::<_, String>(0))
            .map_err(|err| sql_error(sql, err.to_string()))?;
        let mut values = Vec::new();
        for row in rows {
            values.push(row.map_err(|err| sql_error(sql, err.to_string()))?);
        }
        Ok(values)
    }
}

fn validate_sql(sql: &str) -> Result<(), StoreError> {
    if sql.trim().is_empty() {
        return Err(StoreError::EmptySql);
    }
    if sql.contains('\0') {
        return Err(sql_error(
            sql,
            "SQL statement must not contain NUL bytes".to_owned(),
        ));
    }
    Ok(())
}

fn sql_error(sql: &str, detail: String) -> StoreError {
    StoreError::Sql {
        sql: sql.to_owned(),
        detail,
    }
}
