Get-Process git -ErrorAction SilentlyContinue
Remove-Item .git\packed-refs.lock


Fix a UNION type error in projects/interactions/sql/gamma/crm_interactions.sql.

Spark error: [INCOMPATIBLE_COLUMN_TYPE] UNION ... The 91st column of the second table is "BOOLEAN" type which is not compatible with "STRING" at the same column of the first table.

Rule in this file (Core-only, keep it): only the FIRST (main) branch defines the column types. In every other UNION branch (Bridge, BBG, KDM List, any other), placeholder columns must be a plain NULL, never CAST(NULL AS <type>), and literal values must have the same type as the main branch.

Please:
1. List column 91 by name in every branch, with its expression and type.
2. In every non-main branch, replace each CAST(NULL AS ...) with plain NULL (keep the alias). Keep the existing CAST(ci.interaction_date AS DATE) / CAST(ci.meeting_created_date AS DATE) in the Bridge branch.
3. Check every other column in the non-main branches for a type that differs from the main branch (e.g. TRUE/FALSE literals vs STRING 'Y'/'N', numbers vs strings) and report them. Fix only the ones that are clearly placeholders. Report the rest, don't change business logic.
4. Confirm all branches still have the same column count and order.
No git commands, don't touch any other file. Short report: what changed (line numbers) and the column-91 name.



flowchart LR
    subgraph AF["Airflow (Core, YAML DAG via dag_factory)"]
        C["Collector<br/>every 6h"]
        G["Cleaner<br/>nightly"]
    end

    S3[("S3 bucket<br/>(Dell ECS)")]
    PO["Polaris<br/>Iceberg tables"]
    CH[("ClickHouse<br/>monitoring schema")]
    GF["Grafana<br/>dashboards + alerts"]
    U(("Team"))

    C -->|bucket + folder sizes| S3
    C -->|"table size, snapshots,<br/>reclaimable space"| PO
    C -->|metrics| CH

    G -->|"expire snapshots older than 14d<br/>(keeps tags, locks, pins)"| PO
    G -->|"delete unused files<br/>+ Spark temp older than 48h"| S3
    G -->|cleanup log| CH

    CH --> GF
    GF -->|"alert above 85%<br/>or under 7 days left"| U