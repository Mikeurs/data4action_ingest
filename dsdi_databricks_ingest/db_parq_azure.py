"""
This module is used to copy postgres sql pandas df
to parquet and upload to Azure Blob Storage

"""
import logging
import os
import pandas as pd
import psycopg
from azure.storage.blob import BlobServiceClient

logger = logging.getLogger("AZURE_BLOB")

def fetch_data_from_postgres(host, port, database, user, password, query):
    """
    Fetch data from PostgreSQL and return as a Pandas DataFrame.
    
    Parameters:
        host (str): PostgreSQL host.
        port (str): PostgreSQL port.
        database (str): PostgreSQL database name.
        user (str): PostgreSQL username.
        password (str): PostgreSQL password.
        query (str): SQL query to execute.
    
    Returns:
        pd.DataFrame: DataFrame containing the query results.
    """
    try:
        # Connect to PostgreSQL
        conn = psycopg.connect(
            host=host,
            port=port,
            dbname=database,
            user=user,
            password=password
        )
        # Execute query and load data into a DataFrame
        df = pd.read_sql_query(query, conn)
        return df
    except Exception as e:
        logger.warning(f"Error fetching data from PostgreSQL: {e}")
        raise
    finally:
        if conn:
            conn.close()

def write_parquet_to_azure(df, connection_string, container_name, blob_name):
    """
    Write a Pandas DataFrame as a Parquet file to Azure Blob Storage.
    
    Parameters:
        df (pd.DataFrame): DataFrame to write to Parquet.
        connection_string (str): Azure Blob Storage connection string.
        container_name (str): Azure Blob Storage container name.
        blob_name (str): Name of the blob (file) to upload.
    """
    try:
        # Save DataFrame to a local Parquet file
        local_parquet_file = "temp.parquet"
        df.to_parquet(local_parquet_file, engine="pyarrow", index=False)

        # Connect to Azure Blob Storage
        blob_service_client = BlobServiceClient.from_connection_string(connection_string)
        blob_client = blob_service_client.get_blob_client(container=container_name, blob=blob_name)

        # Upload the Parquet file to Azure Blob Storage
        with open(local_parquet_file, "rb") as data:
            blob_client.upload_blob(data, overwrite=True)

        logger.info(f"Parquet file successfully uploaded to Azure Blob Storage: {blob_name}")
    except Exception as e:
        logger.warning(f"Error writing Parquet file to Azure Blob Storage: {e}")
        raise
    finally:
        # Clean up the local Parquet file
        if os.path.exists(local_parquet_file):
            os.remove(local_parquet_file)

def postgres_to_azure_wrapper(postgres_config, azure_config, sql_query):
    """
    Wrapper function to fetch data from PostgreSQL and upload to Azure Blob Storage.
    
    Parameters:
        postgres_config (dict): Dictionary containing PostgreSQL connection details.
        azure_config (dict): Dictionary containing Azure Blob Storage details.
        sql_query (str): SQL query to execute on PostgreSQL.
    """
    try:
        # Fetch data from PostgreSQL
        df = fetch_data_from_postgres(
            host=postgres_config["host"],
            port=postgres_config["port"],
            database=postgres_config["database"],
            user=postgres_config["user"],
            password=postgres_config["password"],
            query=sql_query
        )
        logger.info("Data fetched from PostgreSQL successfully.")

        # Write the data to Azure Blob Storage as a Parquet file
        write_parquet_to_azure(
            df=df,
            connection_string=azure_config["connection_string"],
            container_name=azure_config["container_name"],
            blob_name=azure_config["blob_name"]
        )
    except Exception as e:
        logger.warning(f"An error occurred: {e}")
        raise
