#!/bin/bash
pylint dsdi_databricks_ingest
mypy dsdi_databricks_ingest
bandit dsdi_databricks_ingest -r -c pyproject.toml