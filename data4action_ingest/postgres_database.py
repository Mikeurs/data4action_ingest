"""Database class to manage a single postgres database connection."""

# pylint: disable=missing-function-docstring
# pylint: disable=duplicate-code
import logging
import psycopg
import pandas as pd


class PsycopgDatabase:
    """Generic class to manage a database connection with pyodbc.
    Inherit from this class for a particular database.
    """

    def __init__(self, connect_args: dict):
        self.logger = logging.getLogger(self.__class__.__name__)
        self._conn = psycopg.connect(
            host=connect_args["host"],
            port=connect_args["port"],
            dbname=connect_args["dbname"],
            user=connect_args["user"],
            password=connect_args["password"],
        )
        self.logger.info("Database connected")
        self._cursor = self._conn.cursor()

    def __enter__(self):
        return self

    def __exit__(self, exc_type, exc_val, exc_tb):
        self.close()

    @property
    def connection(self):
        return self._conn

    @property
    def cursor(self):
        return self._cursor

    def commit(self):
        self.connection.commit()

    def close(self, commit=True):
        if commit:
            self.commit()
        self.connection.close()

    def execute(self, sql, params=None):
        """Execute a database query with logging."""
        collapsed_query_str = " ".join(sql.split())
        try:
            self.cursor.execute(sql, params or ())
        except Exception as e:
            self.logger.exception(e, extra={"query": collapsed_query_str})
            raise
        self.logger.debug(
            "Query executed successfully", extra={"query": collapsed_query_str}
        )

    def fetchall(self, df=False):
        rows = self.cursor.fetchall()
        if df:
            return self.to_pd(rows)
        return rows

    def fetchmany(self, n, df=False):
        rows = self.cursor.fetchmany(n)
        if df:
            return self.to_pd(rows)
        return rows

    def query(self, sql, params=None):
        self.execute(sql, params or ())
        return self.fetchall()

    def to_pd(self, rows) -> pd.DataFrame:
        """Convert list of rows to pandas DataFrame"""
        if not rows:
            return pd.DataFrame()
        return pd.DataFrame(rows, columns=[col[0] for col in self.cursor.description])

    def copy_from(self, rows: list[tuple], target_schema: str, target_table: str):
        """Copy data in rows to target"""

        # Get column type OIDs in order - recommended over text data_types
        types = self.query(
            f"""
                select column_name, data_type 
                from information_schema.columns
                where   table_schema = '{target_schema}' and
                        table_name = '{target_table}'
                """
        )
        types = [x[1] for x in types]
        # Clean rows to replace bad timestamps or invalid nulls with Python None
        cleaned_rows = []
        for rec in rows:
            cleaned = tuple(
                None if (v is pd.NaT or pd.isna(v) or (isinstance(v, str) and not v.strip())) else v
                for v in rec
            )
            cleaned_rows.append(cleaned)
        with self.cursor.copy(
            f"COPY {target_schema}.{target_table} FROM STDIN (FORMAT BINARY)"
        ) as copy:
            copy.set_types(types)
            for record in cleaned_rows:
                copy.write_row(record)

    def get_row_count(self, schema: str, table: str, ):
        return self.query(f"SELECT COUNT(*) FROM {schema}.{table}")[0][0]

    def get_row_count_by_date(self, schema: str, table: str, date_col: str):
        query_str = f"SELECT COUNT(*) FROM {schema}.{table} where {date_col} = CURRENT_DATE"
        return self.query(query_str)[0][0]
