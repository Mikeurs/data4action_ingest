"""
This module calls Databricks using the Databricks REST API.
"""
import logging
import json
import requests

# Configure logging
logger = logging.getLogger("DATABRICKS_API")

def get_databricks_token(databricks_instance,
                        databricks_sp_client_id,
                        databricks_sp_client_secret):
    """Get the Databricks access token from the configuration file.

    Args:
        config (dict): The configuration dictionary.

    Returns:
        str: The Databricks access token.
    """
    try:
        client_id = databricks_sp_client_id
        client_secret = databricks_sp_client_secret
        token_url = f"{databricks_instance}/oidc/v1/token"
        token_data = {'grant_type': 'client_credentials', 'scope': 'all-apis'}
        response = requests.post(token_url,
                                auth=requests.auth.HTTPBasicAuth(client_id, client_secret),
                                data=token_data,
                                timeout=120)
        response.raise_for_status()
        token = response.json()["access_token"]
        return token
    except requests.exceptions.RequestException as e:
        logger.warning(f'Failed to get Access Token: {str(e)}')
        logger.info(f'Status code: {response.status_code if response else "N/A"}')
        logger.info(f'Response: {response.text if response else "N/A"}')
        raise

def run_databricks_job(databricks_instance,
                        databricks_sp_client_id,
                        databricks_sp_client_secret,
                        job_id):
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
    databricks_token = get_databricks_token(databricks_instance,
                    databricks_sp_client_id,
                    databricks_sp_client_secret)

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