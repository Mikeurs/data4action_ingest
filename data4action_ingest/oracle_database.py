"""Database class to manage a single OracleDB database connection."""

# pylint: disable=missing-function-docstring
# pylint: disable=duplicate-code
import os
import logging
import oracledb  # type: ignore
import pandas as pd


class OracleDatabase:
    """Generic class to manage a database connection with OracleDB.
    Inherit from this class for a particular database.
    """

    def __init__(self, connect_args: dict):
        self.logger = logging.getLogger(self.__class__.__name__)
        oracledb.init_oracle_client(driver_name="Oracle")
        # Set tuning parameters
        oracledb.defaults.prefetchrows = int(
            os.getenv("oracledb.defaults.prefetchrows", default="100")
        )
        oracledb.defaults.arraysize = int(
            os.getenv("oracledb.defaults.arraysize", default="10000")
        )
        self.logger.debug(
            f"{oracledb.defaults.prefetchrows=} {oracledb.defaults.arraysize=}"
        )
        self._conn = oracledb.connect(
            host=connect_args["host"],
            port=connect_args["port"],
            service_name=connect_args["service_name"],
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
        if df:
            return self.to_pd(self.cursor.fetchall())
        return self.cursor.fetchall()

    def fetchmany(self, n, df=False):
        if df:
            return self.to_pd(self.cursor.fetchmany(n))
        return self.cursor.fetchmany(n)

    def query(self, sql, params=None):
        self.execute(sql, params or ())
        return self.fetchall()

    def to_pd(self, rows) -> pd.DataFrame:
        """Convert list of rows to pandas DataFrame"""
        if not rows:
            return pd.DataFrame()
        return pd.DataFrame(rows, columns=[col[0] for col in self.cursor.description])
