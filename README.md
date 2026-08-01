# On-Premises Oracle to Amazon Aurora PostgreSQL Migration

End-to-end migration of an on-premises Oracle database (Oracle XE, `demo_hr` sample schema) to Amazon Aurora PostgreSQL, using AWS Schema Conversion Tool (SCT) for schema/code conversion and AWS Database Migration Service (DMS) for full load + change data capture (CDC).

## Overview

- **Source**: Oracle Database XE (local), schema `demo_hr` — tables, views, packages, procedures, and triggers.
- **Target**: Amazon Aurora PostgreSQL-Compatible Edition.
- **Schema conversion**: AWS SCT converted Oracle DDL, PL/SQL packages/procedures, and triggers into PostgreSQL-native DDL and PL/pgSQL functions.
- **Data migration**: AWS DMS ran a full load followed by ongoing CDC replication from Oracle LogMiner to Aurora.
- **Connectivity**: An EC2 bastion host with an SSH tunnel bridged the on-premises Oracle instance and the private Aurora cluster.

## Repository structure

| Path | Description |
|---|---|
| [`oracle-schema-script/`](oracle-schema-script) | Original Oracle DDL for the `demo_hr` schema — tables, seed data, packages, procedures, triggers, views. |
| [`schema-conversion/`](schema-conversion) | AWS SCT project files, the generated PostgreSQL conversion scripts, the pre-migration assessment report, and notes on autonomous transaction handling (Oracle → PostgreSQL has no native equivalent, worked around via `dblink`). |
| [`migration-full-cdc/`](migration-full-cdc) | AWS DMS full-load + CDC task artifacts: pre-assessment report, table statistics, and console screenshots (replication instance, source/target endpoints, migration task). |
| [`commands.txt`](commands.txt) | Runbook of every command executed during the migration: SSH tunnel setup, schema/code deployment via `psql`, Oracle `ARCHIVELOG`/supplemental logging setup for CDC, DMS user privilege grants, and troubleshooting steps for DMS Binary Reader/LogMiner permission errors. |

## Migration workflow

1. **Prepare the source** — Enable Oracle `ARCHIVELOG` mode and supplemental logging (full + primary key) so DMS CDC can mine the redo logs. Create a dedicated `dms_user` (and a common `C##DMS_USER` for CDB/PDB setups) with the LogMiner and dictionary privileges DMS requires.
2. **Convert the schema with SCT** — Run AWS SCT to assess and auto-convert the Oracle schema (tables, views, packages, procedures, triggers) to PostgreSQL-compatible DDL/PL/pgSQL.
3. **Manual conversion** — SCT flagged several constructs it couldn't auto-convert (see the [action items summary](<schema-conversion/Database-migration-assessment-report/oracle-db-localhost/aurora-db-aws/Amazon Aurora (PostgreSQL compatible)_aurora-db-aws_Action_Items_Summary.csv>)); these were fixed by hand in `schema-conversion/2.code-for-postgresql.sql`:
   - **Unsupported data types** — SCT generated method stubs for source columns with no direct PostgreSQL equivalent; rewritten manually.
   - **Autonomous transactions** — PostgreSQL has no nested/independent transaction control, and the source code committed inside exception handlers; emulated via `dblink` (see [`schema-conversion/3.autonomous-transaction.txt`](schema-conversion/3.autonomous-transaction.txt)).
   - **`WITH READ ONLY` views** — not supported in PostgreSQL; rewritten as plain views.
   - **Index-organized tables** — no PostgreSQL equivalent; converted to a regular table with a clustering index.
   - **Dynamic SQL and functions SCT couldn't convert** — reviewed and rewritten as user-defined PL/pgSQL functions.
   - **Timezone handling and numeric precision/scale** — set explicitly where SCT left them ambiguous.
4. **Deploy to Aurora** — Apply the converted schema and code (`schema-conversion/1.schema-for-postgresql.sql`, `2.code-for-postgresql.sql`) via `psql` over an SSH tunnel into the private Aurora cluster, and enable the `dblink` extension used by the autonomous-transaction workaround above.
5. **Connectivity** — Stand up an EC2 bastion host and open local/reverse SSH tunnels so the on-prem Oracle listener and the private Aurora endpoint can reach each other for DMS.
6. **Migrate the data** — Run an AWS DMS replication instance with a full-load + CDC task: bulk-load existing rows, then stream ongoing changes from Oracle LogMiner into Aurora.
7. **Validate** — Review DMS table statistics and validation state (see [`migration-full-cdc/oracle-to-aurora-task-full-cdc-table-stats.csv`](migration-full-cdc/oracle-to-aurora-task-full-cdc-table-stats.csv)) and the pre-assessment report to confirm all tables loaded and validated successfully.

## Prerequisites

- Oracle Database (XE or similar) with the `demo_hr` sample schema.
- An Amazon Aurora PostgreSQL cluster.
- AWS SCT and AWS DMS (replication instance, source/target endpoints).
- An EC2 bastion host if the source and/or target are not directly reachable.
- JDBC drivers (not included in this repo — download separately):
  - [Oracle JDBC driver (ojdbc8.jar)](https://www.oracle.com/database/technologies/appdev/jdbc-downloads.html)
  - [PostgreSQL JDBC driver](https://jdbc.postgresql.org/download/)

## Notes

- Hostnames/IPs in [`commands.txt`](commands.txt) are placeholders — substitute your own Aurora endpoint and bastion host address.
- `commands.txt` also documents the DMS Oracle-side permission errors encountered (`ORA-01031: insufficient privileges` for Binary Reader/LogMiner) and the privilege grants that resolved them.
