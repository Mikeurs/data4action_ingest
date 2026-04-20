"""Orchestrate the ingestion process."""

import logging
import os
import shutil
import getpass
import datetime as dt
import pandas as pd
from data4action_ingest.status import Status
from data4action_ingest.postgres_database import PsycopgDatabase
from data4action_ingest.oracle_database import OracleDatabase

logger = logging.getLogger("orchestrator")

def orchestrate(config: dict, secrets: dict) -> None:
    """Orchestrate the ingestion process

    Args:
        config (dict): Config data to use for this run
        secrets (dict): Secrets/credentials
    """
    # Connect to status database
    Status.connect("data4action_ingest", secrets["status_connection_str"])
    # Connect to target staging database
    staging_db_conn_str = {
        "host": config['data4action']["host"],
        "port": config['data4action']["port"],
        "dbname": config['data4action']["dbname"],
        "user": config['data4action']["user"],
        "password": secrets[config['data4action']["password"]]    
    }
    #staging = PsycopgDatabase(secrets["non_sae_connection_str"])
    staging = PsycopgDatabase(staging_db_conn_str)

    for source_name, query_list in config["queries"].items():
        queries = [x for x in query_list if x["active"]]
        if len(queries) == 0:
            continue

        print(queries[0])
        logger.info(f"Starting ingestion for {source_name} database queries")

        # Connect to source
        if source_name == "ctms":
            conn_str = {
                "user": config['cedar']["user"],
                "password": secrets[config['cedar']["password"]],                
                "host": config['cedar']["host"],
                "port": config['cedar']["port"],
                "service_name": config['cedar']["svc"]
            }
            #Connect to Source
            source = OracleDatabase(conn_str)

            # Ingest each query for this source
            for i, query in enumerate(queries, 1):
                query_status = Status(query["target_table"])
                logger.info(
                    f"Beginning ingestion on query {query['file']} "
                    f"({i} of {len(queries)} for {source_name})"
                )
                # pylint: disable=broad-exception-caught
                # Catch any exception for the given query, log it, and move to the next
                try:
                    logger.info(f"source Name: {source_name}")
                    with open(query["file"], "r", encoding="utf8") as f:
                        sql = f.read()
                        logger.info(f"Querying and fetching all data from {source_name}")
                        source.execute("BEGIN APPS.INIT_GVA('CTMS' ,'', 'NA/Dummy'); END;")
                        source.execute(sql)
                        df_returned = source.fetchall(df=True)
                        if df_returned.shape[0] == 0:
                            raise RuntimeError(
                                f"No data returned from {source_name} database"
                                f" for query {query['target_table']}"
                            )
                        #converting the column names to lower case
                        df_returned.columns = df_returned.columns.str.lower()
                        df_returned = df_returned.replace(r"\n",'').replace(r"\r",'').replace(r"\r\n",'')
                        returned_df = handle_timestamps(df_returned)
                        # Load to target database
                        query_status["row_count"] = len(returned_df)
                        # Load to target database
                        update_control(staging, query["target_table"], False)
                        logger.info(f"length of dataframe {len(returned_df)}")
                        #logger.info(f"column types {returned_df.dtypes}")
                        staging.execute(
                        f"TRUNCATE TABLE {query['target_schema']}.{query['target_table']}"
                        )
                        staging.copy_from(list(returned_df.itertuples(index=False, name=None)),
                                                query["target_schema"],
                                                query["target_table"])
                        target_count = staging.get_row_count(
                            query["target_schema"], query["target_table"]
                        )
                        # Verify row counts are equal
                        logger.info(
                            "Verifying row counts in target tables are equal to dataframe"
                        )
                        if len(returned_df) != target_count:
                            raise RuntimeError(
                                f"""Verification failed. Target table {query['target_table']} has
                                    {(target_count)} rows but query result
                                    had {len(returned_df)} rows.""")
                        logger.info(
                            f"""Verification passed. Both query result and
                            target table have {len(returned_df)} rows."""
                        )
                        staging.commit()
                        update_control(staging, query["target_table"], True)
                        query_status["query_count"] = 1
                        query_status.did_work()
                        query_status.write()
                except Exception as e:
                    logger.exception(e)
                    logger.warning(
                        f"Ingestion failed for query {query['target_table']}"
                        f" from {source_name} database"
                    )
                    query_status.error(repr(e))
                    staging.connection.rollback()
                    continue
                else:
                    logger.info(f"Ingestion complete for {query['target_table']}")
                query_status.write()
            source.close()

        elif source_name == "irt":
            conn_str = {
                "user": config['cedar']["user"],
                "password": secrets[config['cedar']["password"]],                
                "host": config['cedar']["host"],
                "port": config['cedar']["port"],
                "service_name": config['cedar']["svc"]
            }
            #Connect to Source
            source = OracleDatabase(conn_str)

            # Ingest each query for this source
            for i, query in enumerate(queries, 1):
                query_status = Status(query["target_table"])
                logger.info(
                    f"Beginning ingestion on query {query['file']} "
                    f"({i} of {len(queries)} for {source_name})"
                )
                # pylint: disable=broad-exception-caught
                # Catch any exception for the given query, log it, and move to the next
                try:
                    logger.info(f"source Name: {source_name}")
                    with open(query["file"], "r", encoding="utf8") as f:
                        sql = f.read()
                        logger.info(f"Querying and fetching all data from {source_name}")
                        source.execute("BEGIN APPS.INIT_GVA('IRT_UB' ,'', 'NA/Dummy'); END;")
                        source.execute(sql)
                        df_returned = source.fetchall(df=True)
                        if df_returned.shape[0] == 0:
                            raise RuntimeError(
                                f"No data returned from {source_name} database"
                                f" for query {query['target_table']}"
                            )
                        #converting the column names to lower case
                        df_returned.columns = df_returned.columns.str.lower()
                        df_returned = df_returned.replace(r"\n",'')\
                                        .replace(r"\r",'').replace(r"\r\n",'')
                        returned_df = handle_timestamps(df_returned)
                        query_status["row_count"] = len(returned_df)
                        # Load to target database
                        update_control(staging, query["target_table"], False)
                        logger.info(f"length of dataframe {len(returned_df)}")
                        staging.execute(
                        f"TRUNCATE TABLE {query['target_schema']}.{query['target_table']}"
                        )
                        staging.copy_from(list(returned_df.itertuples(index=False, name=None)),
                                                query["target_schema"],
                                                query["target_table"])
                        target_count = staging.get_row_count(
                            query["target_schema"], query["target_table"]
                        )
                        # Verify row counts are equal
                        logger.info(
                            "Verifying row counts in target tables are equal to dataframe"
                        )
                        if len(returned_df) != target_count:
                            raise RuntimeError(
                                f"""Verification failed. Target table {query['target_table']} has
                                    {(target_count)} rows but query result
                                    had {len(returned_df)} rows.""")
                        logger.info(
                            f"""Verification passed. Both query result and
                            target table have {len(returned_df)} rows."""
                        )
                        staging.commit()
                        update_control(staging, query["target_table"], True)
                        query_status["query_count"] = 1
                        query_status.did_work()
                        query_status.write()
                except Exception as e:
                    logger.exception(e)
                    logger.warning(
                        f"Ingestion failed for query {query['target_table']}"
                        f" from {source_name} database"
                    )
                    query_status.error(repr(e))
                    staging.connection.rollback()
                    continue
                else:
                    logger.info(f"Ingestion complete for {query['target_table']}")
                query_status.write()
            source.close()
        elif source_name == "edc_cdp":
            conn_str = {
                "user": config['cedar']["user"],
                "password": secrets[config['cedar']["password"]],                
                "host": config['cedar']["host"],
                "port": config['cedar']["port"],
                "service_name": config['cedar']["svc"]
            }
            #Connect to Source
            source = OracleDatabase(conn_str)

            # Ingest each query for this source
            for i, query in enumerate(queries, 1):
                query_status = Status(query["target_table"])
                logger.info(
                    f"Beginning ingestion on query {query['file']} "
                    f"({i} of {len(queries)} for {source_name})"
                )
                # pylint: disable=broad-exception-caught
                # Catch any exception for the given query, log it, and move to the next
                try:
                    logger.info(f"source Name: {source_name}")
                    with open(query["file"], "r", encoding="utf8") as f:
                        sql = f.read()
                        logger.info(f"Querying and fetching all data from {source_name}")
                        source.execute("BEGIN APPS.INIT_GVA('CDP',null,'NA/Dummy'); END;")
                        source.execute(sql)
                        df_returned = source.fetchall(df=True)
                        if df_returned.shape[0] == 0:
                            raise RuntimeError(
                                f"No data returned from {source_name} database"
                                f" for query {query['target_table']}"
                            )
                        #converting the column names to lower case
                        df_returned.columns = df_returned.columns.str.lower()
                        df_returned = df_returned.replace(r"\n",'')\
                                        .replace(r"\r",'').replace(r"\r\n",'')
                        #Handle timestamp nulls
                        returned_df = handle_timestamps(df_returned)
                        query_status["row_count"] = len(returned_df)
                        # Load to target database
                        update_control(staging, query["target_table"], False)
                        logger.info(f"length of dataframe {len(returned_df)}")
                        staging.execute(
                        f"TRUNCATE TABLE {query['target_schema']}.{query['target_table']}"
                        )
                        staging.copy_from(list(returned_df.itertuples(index=False, name=None)),
                                                query["target_schema"],
                                                query["target_table"])
                        target_count = staging.get_row_count(
                            query["target_schema"], query["target_table"]
                        )
                        # Verify row counts are equal
                        logger.info(
                            "Verifying row counts in target tables are equal to dataframe"
                        )
                        if len(returned_df) != target_count:
                            raise RuntimeError(
                                f"""Verification failed. Target table {query['target_table']} has
                                    {(target_count)} rows but query result
                                    had {len(returned_df)} rows.""")
                        logger.info(
                            f"""Verification passed. Both query result and
                            target table have {len(returned_df)} rows."""
                        )
                        staging.commit()
                        update_control(staging, query["target_table"], True)
                        query_status["query_count"] = 1
                        query_status.did_work()
                        query_status.write()
                except Exception as e:
                    logger.exception(e)
                    logger.warning(
                        f"Ingestion failed for query {query['target_table']}"
                        f" from {source_name} database"
                    )
                    query_status.error(repr(e))
                    staging.connection.rollback()
                    continue
                else:
                    logger.info(f"Ingestion complete for {query['target_table']}")
                query_status.write()
            source.close()
        elif source_name == "edc_cad":
            conn_str = {
                "user": config['cedar']["user"],
                "password": secrets[config['cedar']["password"]],                
                "host": config['cedar']["host"],
                "port": config['cedar']["port"],
                "service_name": config['cedar']["svc"]
            }
            #Connect to Source
            source = OracleDatabase(conn_str)

            # Ingest each query for this source
            for i, query in enumerate(queries, 1):
                query_status = Status(query["target_table"])
                logger.info(
                    f"Beginning ingestion on query {query['file']} "
                    f"({i} of {len(queries)} for {source_name})"
                )
                # pylint: disable=broad-exception-caught
                # Catch any exception for the given query, log it, and move to the next
                try:
                    logger.info(f"source Name: {source_name}")
                    with open(query["file"], "r", encoding="utf8") as f:
                        sql = f.read()
                        logger.info(f"Querying and fetching all data from {source_name}")
                        # use BIOFLOW to join edc_audit_trail and edc_ae_mix, from different CEDAR source shcema
                        source.execute("BEGIN APPS.INIT_GVA('BIOFLOW',null,'NA/Dummy'); END;")
                        source.execute(sql)
                        df_returned = source.fetchall(df=True)
                        if df_returned.shape[0] == 0:
                            raise RuntimeError(
                                f"No data returned from {source_name} database"
                                f" for query {query['target_table']}"
                            )
                        #converting the column names to lower case
                        df_returned.columns = df_returned.columns.str.lower()
                        df_returned = df_returned.replace(r"\n",'')\
                                        .replace(r"\r",'').replace(r"\r\n",'')
                        #Handle null timestamps
                        returned_df = handle_timestamps(df_returned)
                        query_status["row_count"] = len(returned_df)
                        # Load to target database
                        update_control(staging, query["target_table"], False)
                        logger.info(f"length of dataframe {len(returned_df)}")
                        staging.execute(
                        f"TRUNCATE TABLE {query['target_schema']}.{query['target_table']}"
                        )
                        staging.copy_from(list(returned_df.itertuples(index=False, name=None)),
                                                query["target_schema"],
                                                query["target_table"])
                        target_count = staging.get_row_count(
                            query["target_schema"], query["target_table"]
                        )
                        # Verify row counts are equal
                        logger.info(
                            "Verifying row counts in target tables are equal to dataframe"
                        )
                        if len(returned_df) != target_count:
                            raise RuntimeError(
                                f"""Verification failed. Target table {query['target_table']} has
                                    {(target_count)} rows but query result
                                    had {len(returned_df)} rows.""")
                        logger.info(
                            f"""Verification passed. Both query result and
                            target table have {len(returned_df)} rows."""
                        )
                        staging.commit()
                        update_control(staging, query["target_table"], True)
                        query_status["query_count"] = 1
                        query_status.did_work()
                        query_status.write()
                except Exception as e:
                    logger.exception(e)
                    logger.warning(
                        f"Ingestion failed for query {query['target_table']}"
                        f" from {source_name} database"
                    )
                    query_status.error(repr(e))
                    staging.connection.rollback()
                    continue
                else:
                    logger.info(f"Ingestion complete for {query['target_table']}")
                query_status.write()
            source.close()
        else:
            raise ValueError("Unrecognized source database in config")



    # AWS Arrow file processing logic
    if "aws_file" in config:
        logger.info("Starting AWS Arrow file ingestion process")

        for file_category, file_configs in config["aws_file"].items():
            for conf in file_configs:
                if not conf.get("active", False):
                    continue

                file_status = Status(conf["target_table"])
                try:
                    # 1. file backup
                    utc_timestamp = dt.datetime.utcnow().strftime("%Y%m%d_%H%M%S")
                    src_file = os.path.join(conf["file_path"], conf["file_name"])
                    bkp_file = os.path.join(
                        conf["bkp_path"], 
                        f"{utc_timestamp}_{conf['file_name']}"
                    )
                    
                    os.makedirs(conf["bkp_path"], exist_ok=True)
                    shutil.copy2(src_file, bkp_file)
                    logger.info(f"Backup created: {bkp_file}")

                    # 2. read and process file
                    df = pd.read_feather(bkp_file)
                    
                    # column rename
                    column_mapping = {c["original"]: c["rename"] for c in conf["selected_columns"]}
                    df = df.rename(columns=column_mapping)
                    
                    # column select order
                    df = df[[c["rename"] for c in conf["selected_columns"]]]

                    # add etl_* columns
                    df["etl_by"] = "etl.user"
                    df["etl_at"] = dt.datetime.utcnow().date()

                    # 3. write to target DB
                    update_control(staging, conf["target_table"], False)
                    
                    with staging.connection.cursor() as cursor:
                        # clean all rows
                        cursor.execute(
                            f"TRUNCATE TABLE {conf['target_schema']}.{conf['target_table']}"
                        )
                        
                        # copy full table to target
                        staging.copy_from(
                            list(df.itertuples(index=False, name=None)),
                            target_schema=conf["target_schema"],
                            target_table=conf["target_table"]
                        )
                        
                        # validate count of rows
                        target_count = staging.get_row_count(
                            conf["target_schema"], conf["target_table"]
                        )
                        if len(df) != target_count:
                            raise RuntimeError(
                                f"Row count mismatch: Source({len(df)}) vs Target({target_count})"
                            )
                    
                    staging.commit()
                    update_control(staging, conf["target_table"], True)
                    
                    # update status
                    file_status["row_count"] = len(df)
                    file_status["query_count"] = 1
                    file_status.did_work()
                    logger.info(f"Successfully loaded {len(df)} rows to {conf['target_table']}")

                except Exception as e:
                    logger.exception(f"Failed to process {conf['file_name']}")
                    staging.connection.rollback()
                    file_status.error(repr(e))
                finally:
                    file_status.write()

    # closing source connection and update
    Status.write_process_status()
    Status.close()

#Function identifies date column and standardizes the format to facilitate insertion into Postgres
def handle_timestamps(df):
    """
    function identifies date column and standardizes the format for db insert.
    """
    for col in df.columns:
        if pd.api.types.is_datetime64_any_dtype(df[col]):
            logger.info(f" datatime column {col}")
            df[col] = pd.to_datetime(df[col],format="%y-%b-%d",errors='coerce')
    #return the processed dataframe
    return df

def update_control(database: PsycopgDatabase, table: str, load_status: bool):
    """Set the status for a table in the control table

    Args:
        database (PsycopgDatabase): database connection
        table (str): Name of table (schema not included)
        load_status (bool): status to set (set to False during update)
    """
    user = getpass.getuser()
    timestamp = dt.datetime.utcnow().strftime("%Y-%m-%d %H:%M:%S")
    query = f"""
    INSERT INTO study_import.load_control  
    VALUES ('{table}', {int(load_status)}::bit(1), '{user}', '{timestamp}')
    ON CONFLICT (process_name) DO UPDATE SET 
    load_status = {int(load_status)}::bit(1), etl_by = '{user}', etl_at = '{timestamp}'
    """
    database.execute(query)
    database.commit()
    logger.info(f"Control table updated: {table} set to {load_status=}")
