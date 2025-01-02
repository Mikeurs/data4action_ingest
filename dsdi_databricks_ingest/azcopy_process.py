"""
This module is used to interact with Azure Blob Storage
upload
"""
import logging
import subprocess
import sys
import shutil
from datetime import datetime
import os
import re

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s - %(levelname)s - %(message)s",
    handlers=[logging.StreamHandler(sys.stdout)],  # Log to console
)

logger = logging.getLogger("AZURE_SYNC")


def sync_files_to_azure(
    storage_account_name: str,
    container_name: str,
    local_directory: str,
    archive_directory: str,
    sas_token: str,
    recursive: bool = False,
    delete_destination: bool = False,
    enable_archive: bool = False,
    mirror_mode: bool = False,
):
    """Sync files/folders to Azure Blob Storage

    Args:
        container_name (str): Name of container/folders to upload files to
        local_directory (str): Source Path to file/s to upload
        archive_directory (str): Archive Path
        sas_token (str): sas token for Azure Blob Storage
        recursive (bool): recursive option
        delete_destination (bool): delete-destination option
        enable_archive (bool): Whether to enable archiving of files
        mirror_mode (bool): If True, enable mirror mode to make 
                            destination an exact mirror of source

    Returns:


    """
    try:
        # Construct the destination URL
        destination_url = (
        f"https://{storage_account_name}.blob.core.windows.net/"
        f"{container_name}?{sas_token}"
        )

        # Construct the AzCopy command
        command = [
            "azcopy_linux_amd64_10.27.1/azcopy",
            "sync",
            local_directory,
            destination_url,
        ]
        # Add the mirror-mode option if specified
        if mirror_mode:
            command.append("--mirror-mode=true")
        else:
            command.append("--mirror-mode=false")

        # Add the recursive option if specified
        if recursive:
            command.append("--recursive=true")
        else:
            command.append("--recursive=false")

        # Add the delete-destination option if specified
        if delete_destination:
            command.append("--delete-destination=true")
        else:
            command.append("--delete-destination=false")

        # Execute the command
        logger.info("Start sync to Azure Blob Storage.")
        result = subprocess.run(command, capture_output=True, text=True, check=False)
        # Log the command output
        logging.info(f"Command output: {result.stdout}")

        # Log the command error only if present
        if result.stderr:
            logging.error(f"Command error: {result.stderr}")

        logger.info("End sync to Azure Blob Storage.")

        # Check for errors
        if result.returncode != 0:
            logger.info(f"Error syncing files: {result.stderr}")
            raise FileNotFoundError("File(s) not uploaded.")
        else:
            logger.info("Files have been successfully synced to Azure Blob Storage.")
        # Check if any files were actually transferred
        match = re.search(r"Number of Copy Transfers Completed:\s*(\d+)", result.stdout)
        if match and int(match.group(1)) > 0:
            logging.info(
                "Files were transferred, checking if files need to be archived."
            )
            # Copy files to archive
            if enable_archive:
                copy_files_to_archive(local_directory, archive_directory)
            else:
                logging.info(
                    "No files were transferred, so no files will be copied to the archive."
                )

    except Exception as e:
        logger.info(f"Error uploading file: {e}")


def copy_files_to_archive(source_directory, archive_directory):
    """Copy files to archive directory

    Args:
        source_directory (str): Source Path to file/s to upload
        archive_directory (str): Archive Path

    Returns:
    """
    try:
        # Create the archive directory if it doesn't exist
        # os.makedirs(archive_directory, exist_ok=True)

        # Get the current datetime
        current_datetime = datetime.now().strftime("%Y%m%d%H%M%S")

        # Move each file to the archive directory with the datetime appended
        for filename in os.listdir(source_directory):
            file_path = os.path.join(source_directory, filename)
            if os.path.isfile(file_path):
                # Construct the new file name with datetime
                new_filename = (
                    f"{os.path.splitext(filename)[0]}_{current_datetime}"
                    f"{os.path.splitext(filename)[1]}"
                )
                new_file_path = os.path.join(archive_directory, new_filename)

                # Move the file
                shutil.copy2(file_path, new_file_path)
                logger.info(f"Copied {filename} to archive as {new_filename}")

    except Exception as e:
        logger.info(f"An error occurred while moving files to archive: {e}")
