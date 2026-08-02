# On-Premises Oracle to Amazon Aurora PostgreSQL Migration

End-to-end migration of an on-premises Oracle database (Oracle XE, `demo_hr` sample schema) to Amazon Aurora PostgreSQL, using AWS Schema Conversion Tool (SCT) for schema/code conversion and AWS Database Migration Service (DMS) for full load + change data capture (CDC).

## Overview

- **Source**: Oracle Database XE (local), schema `demo_hr` — tables, views, packages, procedures, and triggers.
- **Target**: Amazon Aurora PostgreSQL-Compatible Edition.
- **Schema conversion**: AWS SCT converted Oracle DDL, PL/SQL packages/procedures, and triggers into PostgreSQL-native DDL and PL/pgSQL functions.
- **Data migration**: AWS DMS ran a full load followed by ongoing CDC replication from Oracle LogMiner to Aurora.
- **Connectivity**: An EC2 bastion host with an SSH tunnel bridged the on-premises Oracle instance and the private Aurora cluster.

## Architecture

```mermaid
flowchart LR
    subgraph LOCAL["On-Premises / Local Machine"]
        ORA[("Oracle XE<br/>demo_hr schema")]
        SCT["AWS SCT<br/>(schema + code conversion)"]
    end

    subgraph AWS["AWS (VPC)"]
        BASTION["EC2 Bastion Host"]
        DMSREP["AWS DMS Replication Instance<br/>(Full Load + CDC)"]
        AURORA[("Aurora PostgreSQL<br/>demo_hr schema")]
    end

    ORA -- "assess & auto-convert" --> SCT
    SCT -- "converted DDL / PL-pgSQL<br/>psql over SSH tunnel" --> AURORA
    ORA <-. "SSH tunnel<br/>fwd 5433 / rev 1521" .-> BASTION
    BASTION <-. "LogMiner CDC" .-> DMSREP
    DMSREP -- "full load + ongoing CDC" --> AURORA
```

The on-prem Oracle instance and the private Aurora cluster can't reach each other directly, so an EC2 bastion host carries the traffic both ways: a forward SSH tunnel exposes Aurora to `psql` on the local machine (for schema/code deployment), and a reverse SSH tunnel exposes the local Oracle listener to AWS DMS (for LogMiner-based CDC).

## Repository structure

| Path | Description |
|---|---|
| [`oracle-schema-script/`](oracle-schema-script) | Original Oracle DDL for the `demo_hr` schema — tables, seed data, packages, procedures, triggers, views. |
| [`schema-conversion/`](schema-conversion) | AWS SCT project files, the generated PostgreSQL conversion scripts, the pre-migration assessment report, [SCT walkthrough + object-by-object conversion results](<schema-conversion/Screenshots - Oracle (On-premises) to Aurora (PostgreSQL).pdf>), and notes on autonomous transaction handling (Oracle → PostgreSQL has no native equivalent, worked around via `dblink`). |
| [`migration-full-cdc/`](migration-full-cdc) | AWS DMS full-load + CDC task artifacts: pre-assessment report, table statistics, console screenshots (replication instance, source/target endpoints, migration task), and row-count validation queries for [Oracle](migration-full-cdc/validate-row-counts-oracle.sql) vs [Aurora](migration-full-cdc/validate-row-counts-aurora.sql). |
| [`commands.txt`](commands.txt) | Runbook of every command executed during the migration: SSH tunnel setup, schema/code deployment via `psql`, Oracle `ARCHIVELOG`/supplemental logging setup for CDC, DMS user privilege grants, and troubleshooting steps for DMS Binary Reader/LogMiner permission errors. |

## Migration workflow

1. **Prepare the source** — Enable Oracle `ARCHIVELOG` mode and supplemental logging (full + primary key) so DMS CDC can mine the redo logs. Create a dedicated `dms_user` inside the `XEPDB1` pluggable database with the LogMiner, dictionary, and Binary Reader privileges DMS requires.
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
7. **Validate** — Review DMS table statistics and validation state (see [`migration-full-cdc/oracle-to-aurora-task-full-cdc-table-stats.csv`](migration-full-cdc/oracle-to-aurora-task-full-cdc-table-stats.csv)) and the pre-assessment report to confirm all tables loaded and validated successfully. Independently confirm row counts match with [`validate-row-counts-oracle.sql`](migration-full-cdc/validate-row-counts-oracle.sql) and [`validate-row-counts-aurora.sql`](migration-full-cdc/validate-row-counts-aurora.sql).

## Results

All 13 `demo_hr` tables completed full load and passed validation, with CDC replication running on top:

![Table statistics - full load with replication](migration-full-cdc/screenshots/migration-task/table-statistics-full-load-with-replication.png)

Source (Oracle) and target (Aurora PostgreSQL) endpoint connections both tested successfully from the DMS replication instance:

<p>
  <img src="migration-full-cdc/screenshots/source-endpoint/source-endpoint-connection-test-status.png" alt="Source endpoint connection test - successful" width="49%">
  <img src="migration-full-cdc/screenshots/target-endpoint/target-endpoint-connection-test-status.png" alt="Target endpoint connection test - successful" width="49%">
</p>

More screenshots (replication instance, endpoint settings, table mappings, premigration assessments) are in [`migration-full-cdc/screenshots/`](migration-full-cdc/screenshots).

Independent row counts (via [`validate-row-counts-oracle.sql`](migration-full-cdc/validate-row-counts-oracle.sql) / [`validate-row-counts-aurora.sql`](migration-full-cdc/validate-row-counts-aurora.sql), run directly against each database rather than relying on DMS's own statistics) confirm an exact match:

| Table | Oracle | Aurora |
|---|---|---|
| employees | 107 | 107 |
| departments | 27 | 27 |
| countries | 25 | 25 |
| locations | 23 | 23 |
| jobs | 19 | 19 |
| job_history | 10 | 10 |
| audit_log | 3 | 3 |
| inventory | 5 | 5 |
| regions | 5 | 5 |
| salary_history | 5 | 5 |
| inventory_audit | 0 | 0 |
| price_history | 0 | 0 |
| review_history | 0 | 0 |

## Challenges & Solutions

**1. AWS SCT couldn't fully automate the schema conversion**
The [SCT assessment report](<schema-conversion/Database-migration-assessment-report/oracle-db-localhost/aurora-db-aws/Amazon Aurora (PostgreSQL compatible)_aurora-db-aws_Action_Items_Summary.csv>) flagged 13 categories of constructs it couldn't convert automatically — unsupported data types, `WITH READ ONLY` views, index-organized tables, and more. Tables, sequences, views, indexes, constraints, and foreign keys converted cleanly, but 4 PL/SQL packages (`audit_log_pkg`, `hr_analytics_pkg`, `hr_compensation_pkg`, `inventory_pkg`) and 2 triggers needed manual rewrites for constructs SCT couldn't translate — `RAISE_ERROR`, `SYS_REFCURSOR` OUT params, `EXECUTE IMMEDIATE`, `MERGE`, `BULK COLLECT`/`FORALL`, and `PRAGMA AUTONOMOUS_TRANSACTION`. Each was fixed by hand in [`schema-conversion/2.code-for-postgresql.sql`](schema-conversion/2.code-for-postgresql.sql) — see the manual-conversion breakdown in [Migration workflow](#migration-workflow) above, and the full object-by-object results in the [SCT walkthrough PDF](<schema-conversion/Screenshots - Oracle (On-premises) to Aurora (PostgreSQL).pdf>).

**2. Oracle's autonomous transactions have no PostgreSQL equivalent**
Several PL/SQL procedures used `PRAGMA AUTONOMOUS_TRANSACTION` to commit audit-log writes independently of the calling transaction (including inside exception handlers) — PostgreSQL has no nested/independent transaction control. **Fix**: emulate it with the `dblink` extension, opening a separate connection back to the same database to commit the audit write outside the caller's transaction. Details in [`schema-conversion/3.autonomous-transaction.txt`](schema-conversion/3.autonomous-transaction.txt).

**3. DMS CDC failed with `ORA-01031: insufficient privileges`**
`dms_user` (in `XEPDB1`) had the documented LogMiner and dictionary grants, but AWS DMS's Binary Reader still couldn't read CDC data. **Fix**: grant the remaining Binary Reader prerequisites directly to `dms_user` — `SYSDBA`, `SELECT ON SYS.DBA_DIRECTORIES`, and `SELECT ON SYS.V_$TRANSPORTABLE_PLATFORM` — and create explicit Oracle directory objects pointing at the online/archived redo log paths so DMS could locate them. A common CDB-level user (`C##DMS_USER`) was also tried while diagnosing this, but the migration ultimately ran with the PDB-local `dms_user`. See section 5 (and the note in section 7b) of [`commands.txt`](commands.txt).

**4. Bridging an on-prem source and a private Aurora target**
Oracle ran locally with no public endpoint, and Aurora was deployed in a private subnet — neither could reach the other directly. **Fix**: an EC2 bastion host with a forward SSH tunnel (local machine → Aurora, for schema/code deployment via `psql`) and a reverse SSH tunnel (bastion → local Oracle listener, for DMS LogMiner access), with `GatewayPorts yes` enabled in `sshd_config` so the reverse-forwarded port was reachable by DMS. See section 7a of [`commands.txt`](commands.txt).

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
