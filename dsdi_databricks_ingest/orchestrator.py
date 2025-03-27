"""Orchestrate the ingestion process."""

import logging
import datetime as dt
from dsdi_databricks_ingest.status import Status
from dsdi_databricks_ingest.azure_blob import upload_to_azure
from dsdi_databricks_ingest.azcopy_process import sync_files_to_azure
from dsdi_databricks_ingest.db_parq_azure import postgres_to_azure_wrapper
from dsdi_databricks_ingest.db_parq_azure import oracle_to_azure_wrapper
from dsdi_databricks_ingest.db_parq_azure import mssql_to_azure_wrapper
from dsdi_databricks_ingest.db_parq_azure import merge_data_with_hash_sql
from dsdi_databricks_ingest.databricks_job import run_databricks_job

logger = logging.getLogger("orchestrator")

def orchestrate(config: dict, secrets: dict) -> None:
    """Orchestrate the ingestion process

    Args:
        config (dict): Config data to use for this run
        secrets (dict): Secrets/credentials
    """

    # Connect to status database
    Status.connect("dsdi_databricks_ingest", secrets["status_connection_str"])
    acrhive_prefix = dt.datetime.utcnow().strftime("%Y_%m_%d_%H_%M")

    # Uplaod parquet files
    logger.info("Starting ingestion for Parq files")
    for file_source, parq_list in config["files"].items():
        parq_s = [x for x in parq_list if x["active"]]
        if parq_s:
            logger.info(f"File sources: {file_source}")

            for i, parq in enumerate(parq_s, 1):
                try:
                    logger.info(f"Number of File to upload {i}")
                    parq_status = Status(parq["blob"])
                    logger.info(f"File to upload {parq['blob']}")
                    az_part1 = "DefaultEndpointsProtocol=https;AccountName="
                    az_part2 = f"{parq['az_stroage_acc']};"
                    az_part3 = f"AccountKey={secrets['azur_blob_key']};"
                    az_part4 = "EndpointSuffix=core.windows.net"
                    az_connection_string = az_part1 + az_part2 + az_part3 + az_part4
                    logger.info("Connection string established")
                    upload_to_azure(
                        parq["filepath"],
                        parq["blob"],
                        parq["container"],
                        az_connection_string,
                        parq["archive_fldr"],
                        parq["file_ext"],
                    )
                    parq_status["file_count"] = 1
                    parq_status.did_work()
                    parq_status.write()
                except Exception as e:
                    logger.exception(e)
                    logger.warning(f"Upload failed for {parq['blob']}")
                    parq_status.error(repr(e))
                    parq_status.write()
        else:
            logger.info(f"No active files to upload for {file_source}")
    logger.info("Ingestion complete for files")

    # Uplaod parquet folders
    logger.info("Starting ingestion for folders")
    for folder_source, folder_list in config["folders"].items():
        folder_s = [x for x in folder_list if x["active"]]
        if folder_s:
            logger.info(f"Folder sources: {folder_source}")

            for i, fldr in enumerate(folder_s, 1):
                try:
                    logger.info(f"Number of Folders to upload {i}")
                    folder_status = Status(folder_source)
                    logger.info(f"Folder to upload {fldr['container']}")
                    az_sas_key = secrets[fldr['az_sas_name']]
                    logger.info("Connection string established")
                    sync_files_to_azure(
                        storage_account_name = fldr["az_stroage_acc"],
                        container_name = fldr["container"],
                        local_directory = fldr["source_dir"],
                        archive_directory = fldr["archive_dir"],
                        sas_token = az_sas_key,
                        recursive = fldr["recursive"],
                        delete_destination = fldr["del_destination"],
                        enable_archive = fldr["archive_enabled"],
                        mirror_mode = fldr["mirror_enabled"])
                    folder_status["folder_count"] = 1
                    folder_status.did_work()
                    folder_status.write()
                except Exception as e:
                    logger.exception(e)
                    logger.warning(f"Upload failed for {folder_source}")
                    folder_status.error(repr(e))
                    folder_status.write()
        else:
            logger.info(f"No active folders to upload for {folder_source}")
    logger.info("Ingestion complete for folders")

    # Query Postgres and write parquet folders to blobs
    logger.info("Starting ingestion for Postgres Queries")
    # Filter active blobs
    active_blobs = [blob for blob in config["pg_db_parq_blob"] if blob["active"]]
    if active_blobs:
    # Loop over each active blob
        for blob_s in active_blobs:
            try:
                blob_name = blob_s["blob"]
                logger.info(f"Blob Name: {blob_name}")
                blob_status = Status(blob_name)
                az_part1 = "DefaultEndpointsProtocol=https;AccountName="
                az_part2 = f"{blob_s['az_stroage_acc']};AccountKey="
                az_part3 = secrets[blob_s['az_blob_key']]
                az_part4 = ";EndpointSuffix=core.windows.net"
                az_connection_string = az_part1 + az_part2 + az_part3 + az_part4
                logger.info("Connection string established")
                postgres_to_azure_wrapper(postgres_config = {
                        "host": blob_s["host"],
                        "port": blob_s["port"],
                        "database": blob_s["dbname"],
                        "user": blob_s["user"],
                        "password": secrets[blob_s["password"]]},
                        azure_config = {
                        "connection_string": az_connection_string,
                        "container_name": blob_s['container'],
                        "blob_name": f"{blob_name}.parquet"},
                        sql_query = blob_s["query"])
                blob_status["blob_count"] = 1
                blob_status.did_work()
                blob_status.write()
            except Exception as e:
                logger.exception(e)
                logger.warning(f"Upload failed for {blob_name}")
                blob_status.error(repr(e))
                blob_status.write()
    else:
        logger.info("No active blobs to upload for Postgres Queries")
    logger.info("Ingestion complete for Postgres Queries")

    for source_name, query_list in config["queries"].items():
        queries = [x for x in query_list if x["active"]]
        if len(queries) == 0:
            continue

        print(queries[0])
        logger.info(f"Starting ingestion for {source_name} database queries")

        # Connect to source
        if source_name == "ctms":
            # Ingest each query for this source
            for i, query in enumerate(queries, 1):
                #query_status = Status(query["target_table"])
                logger.info(
                    f"Beginning ingestion on query {query['file']} "
                    f"({i} of {len(queries)} for {source_name})"
                )
                # pylint: disable=broad-exception-caught
                # Catch any exception for the given query, log it, and move to the next
                try:
                    logger.info(f"source Name: {source_name}")
                    query_status = Status(source_name)
                    az_part1 = "DefaultEndpointsProtocol=https;AccountName="
                    az_part2 = f"{query['az_stroage_acc']};AccountKey="
                    az_part3 = secrets[query['az_blob_key']]
                    az_part4 = ";EndpointSuffix=core.windows.net"
                    az_connection_string = az_part1 + az_part2 + az_part3 + az_part4
                    with open(query["file"], "r", encoding="utf8") as f:
                        sql = f.read()
                        logger.info(f"Querying and fetching all data from {source_name}")
                        blob_name = query["file"].replace('.sql','').split('/')[1]
                        oracle_to_azure_wrapper(oracle_config = {
                                "host": config['ctms']["host"],
                                "port": config['ctms']["port"],
                                "service_name": config['ctms']["svc"],
                                "user": config['ctms']["user"],
                                "password": secrets[config['ctms']["password"]]},
                                azure_config = {
                                "connection_string": az_connection_string,
                                "container_name": query['container'],
                                "blob_name": f"{blob_name}.parquet"},
                                sql_query = sql,
                                gva =config['ctms']["gva"],
                                archive_config = {
                                "archive_container_name": query['archive_container'],
                                "archive_blob_name": f"{acrhive_prefix}_{blob_name}.parquet"})
                        merge_data_with_hash_sql(temp_view_name=query["temp_view"],
                                target_table=query["target_table"],
                                merge_key=query["merge_key"],
                                parquet_path=query['table_path'],
                                server_hostname=config['dsdi_catalog']["host"],
                                http_path=config['dsdi_catalog']["path"],
                                client_id=config['dsdi_catalog']["db_sp_client_id"],
                                client_secret=secrets[config['dsdi_catalog']["db_sp_client_secret"]],
                                exclude_columns=query['exclude_columns'])                        
                        query_status["query_count"] = 1
                        query_status.did_work()
                        query_status.write()
                except Exception as e:
                    logger.exception(e)
                    logger.warning(
                        f"Ingestion failed for query {query['file']}"
                        f" from {source_name} database"
                    )
                    query_status.error(repr(e))
                    continue

            # closing source connection
            #source.close()

        elif source_name == "DMPP":
            # Ingest each query for this source
            for i, query in enumerate(queries, 1):
                query_status = Status(source_name)
                blob_name = query["file"].replace('.sql','').split('/')[1]
                logger.info(
                    f"Beginning ingestion on query {query['file']} "
                    f"({i} of {len(queries)} for {source_name})"
                )
                # pylint: disable=broad-exception-caught
                # Catch any exception for the given query, log it, and move to the next
                try:
                    logger.info(f"source Name: {source_name}")
                    query_status = Status(source_name)
                    az_part1 = "DefaultEndpointsProtocol=https;AccountName="
                    az_part2 = f"{query['az_stroage_acc']};AccountKey="
                    az_part3 = secrets[query['az_blob_key']]
                    az_part4 = ";EndpointSuffix=core.windows.net"
                    az_connection_string = az_part1 + az_part2 + az_part3 + az_part4
                    with open(query["file"], "r", encoding="utf8") as f:
                        sql = f.read()
                        logger.info(f"Querying and fetching all data from {source_name}")
                        # Load to blob storage as parquet
                        mssql_to_azure_wrapper(mssql_config = {
                                "host": config['dmpp']["host"],
                                "database": config['dmpp']["dbname"],
                                "user": config['dmpp']["user"],
                                "password": secrets[config['dmpp']["password"]]},
                                azure_config = {
                                "connection_string": az_connection_string,
                                "container_name": query['container'],
                                "blob_name": f"{blob_name}.parquet"},
                                sql_query = sql,
                                archive_config = {
                                "archive_container_name": query['archive_container'],
                                "archive_blob_name": f"{acrhive_prefix}_{blob_name}.parquet"})
                        merge_data_with_hash_sql(temp_view_name=query["temp_view"],
                                target_table=query["target_table"],
                                merge_key=query["merge_key"],
                                parquet_path=query['table_path'],
                                server_hostname=config['dsdi_catalog']["host"],
                                http_path=config['dsdi_catalog']["path"],
                                client_id=config['dsdi_catalog']["db_sp_client_id"],
                                client_secret=secrets[config['dsdi_catalog']["db_sp_client_secret"]],
                                exclude_columns=query['exclude_columns'])
                        query_status["query_count"] = 1
                        query_status.did_work()
                        query_status.write()
                except Exception as e:
                    logger.exception(e)
                    logger.warning(
                        f"Ingestion failed for query {query['file']}"
                        f" from {source_name} database"
                    )
                    query_status.error(repr(e))
                    continue

        else:
            raise ValueError("Unrecognized source database in config")
    
    # Execuuute Databricks Jobs
    logger.info("Starting Databricks Jobs")
    # Filter active databricks jobs
    active_db_jobs = [jobs for jobs in config["db_jobs"] if jobs["active"]]
    if active_db_jobs:
    # Loop over each active_db_jobs
        for job_s in active_db_jobs:
            try:
                job_name = job_s["job_name"]
                logger.info(f"Job Name: {job_name}")
                job_status = Status(job_name)
                run_databricks_job(databricks_instance = job_s["databricks_int_url"],
                        databricks_sp_client_id = job_s["db_sp_client_id"],
                        databricks_sp_client_secret = secrets[job_s["db_sp_client_secret"]],
                        job_id = job_s["job_id"])
                job_status["job_count"] = 1
                job_status.did_work()
                job_status.write()
            except Exception as e:
                logger.exception(e)
                logger.warning(f"Upload failed for {job_name}")
                job_status.error(repr(e))
                job_status.write()
    else:
        logger.info("No active Databricks Jobs")
    logger.info("End Databricks Jobs")

    # closing source connection and update
    Status.write_process_status()
    Status.close()
