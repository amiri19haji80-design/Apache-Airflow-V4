Hi. I'm in the `pipelines` repo (branch fix/crm-ce-task-name). We're porting a Nucleus change ("BBG Chat" + a few CRM+ updates) into Core for the CRM interactions pipeline. I've already made most of the edits by hand. I need you to (A) double-check my edits, (B) do the DAG wiring, and (C) build the last missing source. Then give me a short report.

Ground rules, please follow them strictly:
- No git commands that write (no add/commit/push/stash/checkout/reset). I do git myself.
- Don't run any pipeline, Spark job, or anything that touches S3, Polaris, ClickHouse or Airflow.
- Only touch the files listed below. Don't touch main.py, crm_landing_cleanup.py, or anything for truth_cc / mast_cc / other teams.
- Don't change the Core framework repo, only this pipelines repo.
- Never write passwords, keys or hostnames with credentials into any file.
- If something looks wrong in my edits, don't silently fix it. Tell me in the report (file + line + what's wrong + the fix you suggest). Exception: obvious typos like a missing comma or broken YAML indent; fix those and list them.

The Nucleus reference code is here (read-only, don't edit it):
C:\Users\h95527\OneDrive - BNP Paribas\Desktop\Repos\factory

-------------------------------------------------
PART A: check what I already did (steps 1–8)
-------------------------------------------------
1. projects/interactions/sql/crm_plus/fact_meeting.sql
   Added `interaction_source AS requested_by` as the last column. Must keep `TO_DATE(meeting_date, 'dd-MMM-yyyy')` as it is (we did NOT port Nucleus's TO_TIMESTAMP on purpose).

2. projects/interactions/sql/crm_plus/fact_all_interactions.sql
   Added `requested_by` as the last column in all 4 UNION branches (`pm.requested_by` in CRM+, `NULL requested_by` in the other 3). Check commas, and that all 4 branches have the same number of columns.

3. projects/interactions/sql/interactions/fact_union_meeting_contact_participants.sql
   WHERE now also keeps rows where the client is AM/WM (OR EXISTS on dim_client_info). Compare with Nucleus:
   2_silver/crm/crm_plus/interactions/sql/fact_union_meeting_contact_participants.sql
   The only allowed difference is our `CAST(NULL AS STRING) registration_status`.

4. projects/interactions/sql/crm_plus/bbg_chat_interactions.sql (new)
   Ported from Nucleus 2_silver/crm/bbg_chat/sql/bbg_chat_interactions.sql. We added CASTs on the 5 chat count/flag columns on purpose. Check the logic matches Nucleus otherwise, and that every table alias used in the SQL exists in the task sources in tasks.yaml.

5. projects/interactions/sql/gamma/crm_interactions.sql
   - Main branch: added requested_by + 7 chat_* columns as CAST(NULL AS ...) right after creation_source.
   - Bridge branch: same 9 columns as plain NULL.
   - New UNION ALL branch reading `bbg_chat_interactions bbg`.
   Most important check: all 3 branches (main, bridge, bbg) must have exactly the same number of columns, in the same order, by name. Please list the column count per branch. Compare the bbg branch to Nucleus 3_gold/crm/sql/crm_interactions.sql.

6. Skipped on purpose: gamma/tableau_interactions.sql is not used by any task.

7. sources/apex/bbg_contact_mapping/ (new: app.yaml + sql/bbg_contact_mapping.sql)
   Copied from sources/apex/bridge_contact_mapping. Check app.yaml matches that pattern and the SQL is plain Oracle (no Spark syntax, no trailing semicolon).

8. projects/interactions/tasks.yaml
   - New task `bbg_chat_interactions` (copy of bridge_cap_intro settings). Its first source has a placeholder `polaris.alpha.TODO_STEP_10.bbg_chat_monitor`; leave it for Part C.
   - Added bbg_chat_interactions as a source of the `crm_interactions` task.
   - Added dim_client_info as a source of `fact_union_meeting_contact_participants`.
   Check the file is valid YAML (parse it with python yaml, read-only), the indentation of my new lines matches the neighbours, and every `polaris.beta.trusted.crm_plus.X` I reference really exists as a task with that name/domain (and no table_name override).

Also check one thing for me: does sql/gamma/crm_interactions_partitioned.sql (or any other gamma SQL) use `SELECT *` / `i.*` from fact_all_interactions? If yes, tell me, because the new requested_by column would then reach that table too.

-------------------------------------------------
PART B: step 9, DAG wiring (dags/crm_interactions.yaml)
-------------------------------------------------
- Add `bbg_contact_mapping` to the alpha_apex group, the same way bridge_contact_mapping is listed.
- Add these edges next to the existing bridge_cap_intro edges, same format:
  sources.apex.bbg_contact_mapping >> projects.interactions.bbg_chat_interactions
  projects.interactions.dim_emp_info >> projects.interactions.bbg_chat_interactions
  projects.interactions.fact_original_bnp_participant_priority >> projects.interactions.bbg_chat_interactions
  projects.interactions.bbg_chat_interactions >> projects.interactions.crm_interactions
  projects.interactions.dim_client_info >> projects.interactions.fact_union_meeting_contact_participants
- Check every name in the edges matches a real task/source name. Check the YAML parses.

-------------------------------------------------
PART C: step 10, the BBG chat bronze source
-------------------------------------------------
In Nucleus this is 1_bronze/gmlabllm/bbg_chat_monitor (app.json + app.py). It reads the LATEST .csv under the S3 prefix `raw_data_input/gmlabllm/` in the factory bucket, reads it with encoding utf-8-sig and sep ",", drops "Unnamed" index columns, fails if the file is empty or misses expected columns, and overwrites the table.

1. First look at how existing Core sources in this repo read files from S3 or a landing folder (for example sources/crm/crm_ce with modules/crm_bronze.py, and any others you find). Pick the closest existing pattern and tell me which one and why.
2. Build sources/<right folder>/bbg_chat_monitor following that pattern. Keep it small and readable, with short comments.
3. Replace the placeholder in tasks.yaml (`polaris.alpha.TODO_STEP_10.bbg_chat_monitor`) with the real table name this source writes to.
4. Add the source to the right alpha group in dags/crm_interactions.yaml, plus the edge: <that source> >> projects.interactions.bbg_chat_interactions
5. If no existing pattern can do "read latest CSV from an S3 prefix" without changing the Core framework, STOP. Don't invent a framework change. Just explain the options in the report.

-------------------------------------------------
REPORT (please keep it short)
-------------------------------------------------
For each step 1–10: OK or PROBLEM, with file:line and a one-line reason.
Then: the column count per branch for step 5, the list of files you changed, and anything you're unsure about.