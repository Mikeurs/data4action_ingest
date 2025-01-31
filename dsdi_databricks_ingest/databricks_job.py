"""
This module calls Databricks using the Databricks REST API.
"""
import logging
import json
import requests

# Configure logging
logger = logging.getLogger("DATABRICKS_API")

def run_databricks_job(databricks_instance, databricks_token, job_id):
    """
    Triggers a run for a specified Databricks job using the REST API.

    Args:
        databricks_instance (str): The URL of the Databricks instance.
        databricks_token (str): Databricks personal access token.
        job_id (int): The ID of the job to run.

    Returns:
        dict: The response from the Databricks API if successful.
        None: If the request failed.
    """

    # API endpoint to run a job
    url = f'{databricks_instance}/api/2.2/jobs/run-now'

    # Headers for authentication
    headers = {
        'Authorization': f'Bearer {databricks_token}',
        'Content-Type': 'application/json'
    }

    # Data payload with the job ID
    data = {
        'job_id': job_id
    }

    # Sending the request to run the job
    try:
        response = requests.post(url, headers=headers, data=json.dumps(data), timeout=120)
        # Check the response status
        response.raise_for_status()
        logger.info('Job submitted successfully.')
        parsed_json = response.json()
        logger.info(f"Job run ID: {parsed_json['run_id']} for job ID: {job_id}.")
        return parsed_json['run_id']
    except requests.exceptions.RequestException as e:
        logger.warning(f'Failed to submit job for job ID {job_id}: {str(e)}')
        logger.info(f'Status code: {response.status_code if response else "N/A"}')
        logger.info(f'Response: {response.text if response else "N/A"}')
        raise