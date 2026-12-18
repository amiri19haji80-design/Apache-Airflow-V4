New task: port the latest Nucleus CRM changes into Core (pipelines repo). Please read this whole message before starting.

=== REPOS ===
- Core pipelines repo (you work here): C:\Users\h95527\OneDrive - BNP Paribas\Desktop\Pipelines_final\pipelines   (branch fix/crm-ce-task-name)
- Nucleus repo (READ-ONLY reference): C:\Users\h95527\OneDrive - BNP Paribas\Desktop\Repos\factory
  - OLD state = commit e296810a (what Core was last synced to)
  - NEW state = commit 0ad4f7f8 (current master)
- The full Nucleus diff OLD -> NEW is saved here: C:\Users\h95527\OneDrive - BNP Paribas\Desktop\Repos\nucleus_crm_2026-12-18.diff
  You can also read any old/new file with: git -C <factory path> show e296810a:<path>  /  git -C <factory path> show 0ad4f7f8:<path>

=== HARD RULES ===
- No git write commands (no add/commit/push/checkout/stash/reset). Read-only git only.
- Do not run anything against S3, Polaris, ClickHouse, Spark or Airflow.
- Do not edit the Nucleus repo. Do not edit the Core framework. Only the pipelines repo.
- Do not touch main.py, crm_landing_cleanup.py, or other teams' files (cc, truth_cc, mast_cc, rates).
- Never write passwords, keys or tokens into files.
- Port business logic EXACTLY as Nucleus has it. Do not "improve" or simplify it.
- If something has no clear Core equivalent (for example a brand-new source table that doesn't exist in Core), do NOT invent it. Skip that item, finish the rest, and explain it in the report.
- crm_interactions.sql and its task already contain intentional Core-only changes for Allegro (a row_id column and Allegro-compatible column types, commit "Fix : add row_id and Allegro types to Crm_interactions"). Keep them exactly. When adding new Nucleus columns, keep row_id and the Allegro type casts as they are, and report where you placed the new columns relative to row_id.

=== HOW TO PORT EACH FILE (important) ===
Core files are NOT 1:1 copies of Nucleus; they contain intentional Core-only differences. For every file:
1. Compare the Core file with the Nucleus OLD version (e296810a) -> these differences are Core-only and must be KEPT.
2. Look at what changed in Nucleus from OLD to NEW (the diff file).
3. Apply only that Nucleus change on top of the Core file. Port the FINAL state (0ad4f7f8), not commit by commit.

=== WHAT CORE LOOKS LIKE (short) ===
- Pipelines are YAML + SQL. Sources: sources/<system>/<name>/app.yaml (alpha). Transforms: projects/interactions/tasks.yaml (beta trusted / post-trusted / gamma), SQL under projects/interactions/sql/. DAG wiring: dags/crm_interactions.yaml (alpha groups + "edge:" lines).
- Every table a task reads must be listed in that task's "sources:" in tasks.yaml (table + alias), and the producing task needs an edge to the consuming task in dags/crm_interactions.yaml.
- Silver/gold SQL is Spark SQL. Source SQL for Oracle/SQL Server stays in that database's dialect.
- Nucleus Python transforms (app.py) are rewritten in Core as plain SQL (see projects/interactions/sql/crm_plus/bridge_cap_intro.sql for an example of a Nucleus app.py rewritten as SQL).
- Nucleus app.json lists each step's inputs/outputs; use it to find which Core tables/aliases are needed. Find the Core table name by searching tasks.yaml for an existing task that already produces or reads that table.

=== FILES TO PORT (21 changed in Nucleus), by layer ===

BRONZE
1. 1_bronze/crm/utils/crm_bronze.py (CSV quote parsing disabled in CRMPlusBronze.spark_read for unquoted .dat extracts)
   -> find how Core reads the CRM+ bronze files (sources/crm/... app.yaml format options or a module) and apply the equivalent setting. If Core reads CRM+ differently and the change doesn't apply, say so.
2. 1_bronze/crm/crm_plus/app.py (fix flow of client hierarchy files)
   -> find the Core equivalent under sources/crm/ and apply. Report if there is none.
   Skip: README.md files.

SILVER (Core: projects/interactions/sql/crm_plus/ + tasks.yaml)
3. 2_silver/crm/bbg_chat/sql/bbg_chat_interactions.sql (+ schemas.py, app.json)
   -> Core file: projects/interactions/sql/crm_plus/bbg_chat_interactions.sql, task "bbg_chat_interactions".
   Nucleus enriched it with ADAGE, Optimus and CRM coverage, added a Y-2 filter (INTERVAL 2 YEARS), fixed GBL/sub-GBL and the RoomId > CallId > UniqueId logic.
   Keep our Core-only differences: the CAST(... AS BIGINT/BOOLEAN) on the 5 chat count/flag columns, and our source aliases.
   New joined tables -> add them to the task's sources in tasks.yaml using the Core tables that already exist (search tasks.yaml for adage / optimus / coverage), plus DAG edges.
4. 2_silver/crm/bridge_cap_intro/app.py (Y-2 filter with INTERVAL 2 YEARS)
   -> Core file: projects/interactions/sql/crm_plus/bridge_cap_intro.sql. Add the same filter in Spark SQL.
5. 2_silver/crm/crm_plus/sql/dim_contact_audit.sql -> projects/interactions/sql/crm_plus/dim_contact_audit.sql (find it).
6. 2_silver/crm/crm_plus/sql/dim_kdm_contacts.sql (NEW file) + crm_plus/app.json + schemas.py
   -> create projects/interactions/sql/crm_plus/dim_kdm_contacts.sql and a new task "dim_kdm_contacts" in tasks.yaml (layer beta, sub_layer trusted, domain crm_plus, same style as neighbouring crm_plus tasks), its sources from app.json, and DAG edges. Check in app.json which downstream step uses it and wire that too.

GOLD (Core: projects/interactions/sql/gamma/)
7. 3_gold/crm/sql/crm_interactions.sql (+ app.json, schemas.py)
   -> Core file: projects/interactions/sql/gamma/crm_interactions.sql, task "crm_interactions".
   Nucleus changes: sales referential + RMPM added, Y-2+/KDM-list filtering, keep_duplicates dedup restricted to CRM+ and CRM CE, myclient dependency removed, BBG branch changes.
   Keep our Core-only differences:
   - The query is a UNION ALL of branches (main, Bridge, BBG). ALL branches must have exactly the same columns in the same order.
   - In the MAIN branch, placeholder columns are typed: CAST(NULL AS STRING/BIGINT/BOOLEAN...).
   - In the Bridge and BBG branches, placeholder columns are plain NULL (no CAST). Bridge also casts interaction_date / meeting_created_date to DATE. Keep that.
   - The final SELECT is i.* followed by the permission / m360 columns. Keep it.
   - Add NEW columns at the END of each branch (after the last existing column), same position in every branch.
   New source tables (sales referential, RMPM): add to the task's sources in tasks.yaml only if a Core table for them already exists. If not, stop on this part and report exactly which Nucleus table is needed.
8. 3_gold/crm/sql/crm_data_quality_meetings.sql (1 line) -> projects/interactions/sql/gamma/crm_data_quality_meetings.sql.
   Skip: 3_gold/crm/sql/hive.sql, 3_gold/crm/sql/tableau_interactions.sql, README.md (not used in Core).

DAG
9. airflow/dags/late_morning/dag_crm.py
   -> translate any new/removed dependency into dags/crm_interactions.yaml (alpha groups + edge lines). Remove edges only if the dependency was really removed in Nucleus (e.g. the myclient one), and only if Core has it.

=== CHECKS BEFORE YOU FINISH ===
- Parse tasks.yaml and dags/crm_interactions.yaml with python yaml (read-only) and confirm all edges resolve to real task/source names.
- For crm_interactions.sql: count the columns of each UNION branch and confirm they are equal and in the same order.
- Every alias used in a SQL file exists in that task's sources.

=== REPORT (keep it short) ===
1. Per item 1-9: DONE / SKIPPED / NEEDS DECISION + one line why, with file:line.
2. Any new source table Core is missing (exact Nucleus name).
3. Schema changes per output table: columns added / removed / type changed. (We need this to know which Iceberg/ClickHouse tables must be recreated.)
4. The column count per UNION branch in crm_interactions.sql.
5. Output of git status and git diff --stat (read-only).