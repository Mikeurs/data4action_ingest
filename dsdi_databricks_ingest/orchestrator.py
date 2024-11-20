"""Orchestrate the ingestion process."""

import logging
from dsdi_databricks_ingest.status import Status
from dsdi_databricks_ingest.azure_blob import upload_to_azure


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
        logger.info(f"File sources: {file_source}")

        try:
            for i, parq in enumerate(parq_s, 1):
                logger.info(f"Number of File to upload {i}")
                parq_status = Status(parq["blob"])
                logger.info(f"File to upload {parq['blob']}")
                az_part1 = f"DefaultEndpointsProtocol=https;AccountName={parq['az_stroage_acc']};"
                az_part2 = f"AccountKey={secrets['azur_blob_key']};EndpointSuffix=core.windows.net"
                az_connection_string = az_part1 + az_part2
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

    Status.write_process_status()
    Status.close()
