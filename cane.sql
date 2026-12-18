Good work. Three follow-ups, same rules as before (no git writes, no runs, Nucleus repo read-only):

1. projects/interactions/sql/gamma/crm_interactions_gold.sql (Allegro/ClickHouse copy): add the new upstream columns (chat_room_id, has_interaction, keep_duplicates, rmpm_group, rmpm_group_id, rmpm_group_country, plus the 2 sales_referential columns from step 2) following its header rule (before row_id), and add matching clickhouse_column_types entries in tasks.yaml using the same type conventions as the existing entries. Keep row_id and all Allegro type casts unchanged.

2. Port sales_referential from Nucleus (0ad4f7f8):
   - read 3_gold/sales_referential, 2_silver/sales_referential and the APEX bronze source it reads (T_APEX_SALES_REFERENTIAL_*),
   - create the alpha source the same way as sources/apex/bbg_contact_mapping (app.yaml + Oracle SQL, no trailing semicolon),
   - port silver/gold logic as Spark SQL task(s) in tasks.yaml (domain crm_plus, same style as neighbours),
   - then add the LEFT JOIN sales_referential sr ON UPPER(i.employee_uid) = sr.BNPP_UID and the 2 columns (sales_referential_coverage, sales_referential_team_name) to crm_interactions.sql exactly as Nucleus does, at the END of every UNION branch / in the same position as Nucleus,
   - add sources + DAG edges.
   If the Nucleus logic needs something Core can't do, stop and report.

3. Check the edge sources.sharepoint.institutional_client_dev >> dim_kdm_contacts: which source/table does dim_kdm_contacts really read (c100_shared?), is "institutional_client_dev" a DEV-only source, and what is the PRD equivalent? Don't change it, just report.

Then re-run the checks (YAML parse, edges, aliases, UNION column counts) and give a short report: what changed, final column count of crm_interactions and crm_interactions_gold, and the full list of tables whose schema changed.