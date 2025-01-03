"""Orchestrate the ingestion process."""

import logging
from dsdi_databricks_ingest.status import Status
from dsdi_databricks_ingest.azure_blob import upload_to_azure
from dsdi_databricks_ingest.azcopy_process import sync_files_to_azure
from dsdi_databricks_ingest.db_parq_azure import postgres_to_azure_wrapper

logger = logging.getLogger("orchestrator")

def orchestrate(config: dict, secrets: dict) -> None:
    """Orchestrate the ingestion process

    Args:
        config (dict): Config data to use for this run
        secrets (dict): Secrets/credentials
    """

    # Connect to status database
    Status.connect("dsdi_databricks_ingest", secrets["status_connection_str"])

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

    Status.write_process_status()
    Status.close()
