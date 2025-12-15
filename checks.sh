#!/bin/bash
pylint data4action_ingest
mypy data4action_ingest
bandit data4action_ingest -r -c pyproject.toml