FROM gitlab-ea.beigenecorp.net:5050/dsoe_si/dataexe_containers/py-etl3.9.18:1.0.1

WORKDIR /usr/src/app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY config.yaml pyproject.toml secrets ./
COPY dsdi_databricks_ingest ./dsdi_databricks_ingest/
COPY azcopy_linux_amd64 ./azcopy_linux_amd64/

ENTRYPOINT ["python", "-m", "dsdi_databricks_ingest"]
