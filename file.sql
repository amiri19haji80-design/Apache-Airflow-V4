---
id: 20261204-compass-dev-conn
kind: fix
behaviour_change: no
files:
  - src/core/mappings/config/golden_sources/databases.yaml
tests: []
decisions: []
escalate: no
check_summary: |
  mapping-only change, no code paths touched
---

## What

DEV/STG Compass now connects with the read-only COMPASS_R account through the Airflow
connection `compass`, the same setup PRD already uses.

## Why

The DEV CyberArk object for COMPASS no longer matches the database password, so every
DEV Compass alpha task failed with ORA-01017 (invalid username/password).
COMPASS_R with the Airflow connection logs in and sees the COMPASS tables.

## How it was verified

Manual login to eurvlid24548 / 1hvfr410 as COMPASS_R: login OK, COMPASS tables visible.
The DEV Airflow connection `compass` holds the password, no secret in the repo.

## Risks

Only the DEV_STG block of `compass` changes. PRD and compass_uat are untouched.
If the Airflow connection is missing on DEV, the Compass tasks fail at connect time.