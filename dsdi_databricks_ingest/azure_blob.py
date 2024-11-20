"""
This module is used to interact with Azure Blob Storage
upload files
"""
import logging
import os
import shutil
from datetime import datetime
from azure.storage.blob import BlobServiceClient

logger = logging.getLogger("AZURE_BLOB")


# Function to upload file to Azure Blob Storage
def upload_to_azure(
    file_path: str,
    blob_name: str,
    container_name: str,
    azure_connection_string: str,
    destination_path: str,
    fl_ext: str
):
    """Upload file to Azure Blob Storage

    Args:
        file_path (str): Path to file to upload
        blob_name (str): Name of blob to create
        container_name (str): Name of container to upload to
        azure_connection_string (str): Connection string for Azure Blob Storage
        destination_path (str): Path to move the file to after upload
        fl_ext (str): File extension

    Returns:


    """
    try:
        timestamp = datetime.now().strftime("%Y%m%d%H%M%S")
        parquet_filename = f"{blob_name}{fl_ext}"
        #parquet_filename = f"{blob_name}_{timestamp}{fl_ext}"
        blob_service_client = BlobServiceClient.from_connection_string(
            azure_connection_string
        )
        logger.info("Azure Blob Storage connection established.")
        blob_client = blob_service_client.get_blob_client(
            container=container_name, blob=parquet_filename
        )
        logger.info("Azure Blob Storage blob client created.")
        with open(file_path, "rb") as data:
            blob_client.upload_blob(data, overwrite=True)
        # Verify if the file was uploaded
        if blob_client.exists():
            logger.info(f"File '{parquet_filename}' uploaded successfully.")
            new_file_name = f"{destination_path}{blob_name}_{timestamp}{fl_ext}"
            move_file(file_path, new_file_name)
        else:
            raise FileNotFoundError(f"File not uploaded {parquet_filename}.")
    except Exception as e:
        logger.error(f"Error uploading file: {e}")
        raise e


def move_file(source_path: str, destination_path: str):
    """Move a file from one location to another
    args:
        source_path (str): The path to the source file
        destination_path (str): The path to the destination file
    """
    try:
        # Ensure the source file exists
        if not os.path.isfile(source_path):
            print(f"Source file '{source_path}' does not exist.")
            return
        # Move the file
        shutil.move(source_path, destination_path)
        logger.info(f"File moved from '{source_path}' to '{destination_path}'.")

    except Exception as e:
        logger.error(f"Error moving file: {e}")
