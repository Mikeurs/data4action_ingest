#!/bin/bash
pylint ctms_databricks_ingest
mypy ctms_databricks_ingest
bandit ctms_databricks_ingest -r -c pyproject.toml