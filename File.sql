cd "C:\Users\h95527\OneDrive - BNP Paribas\Desktop"
git diff --no-index -w Pipelines_final/pipelines/projects/interactions/sql/crm_plus/fact_all_interactions.sql Repos/factory/2_silver/crm/crm_plus/sql/fact_all_interactions.sql
git diff --no-index -w Pipelines_final/pipelines/projects/interactions/sql/crm_plus/fact_meeting.sql Repos/factory/2_silver/crm/crm_plus/sql/fact_meeting.sql
git diff --no-index -w Pipelines_final/pipelines/projects/interactions/sql/crm_plus/dim_contact_info.sql Repos/factory/2_silver/crm/crm_plus/sql/dim_contact_info.sql
git diff --no-index -w Pipelines_final/pipelines/projects/interactions/sql/interactions/fact_union_meeting_contact_participants.sql Repos/factory/2_silver/crm/crm_plus/interactions/sql/fact_union_meeting_contact_participants.sql



cd Repos\factory
git diff -w (git rev-list -1 --first-parent --before="2026-11-26" HEAD) HEAD -- 3_gold/crm/sql/crm_interactions.sql 3_gold/crm/sql/tableau_interactions.sql