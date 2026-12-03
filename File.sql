- name: bbg_chat_interactions
  layer: beta
  sub_layer: trusted
  engine: spark
  write_mode: overwrite
  metadata: {domain: crm_plus}
  spark_config: {additional_configs: {spark.sql.ansi.enabled: "false"}}
  transform:
    sql_file: sql/crm_plus/bbg_chat_interactions.sql
    sources:
      - {table: polaris.alpha.TODO_STEP_10.bbg_chat_monitor, alias: bbg_chat_monitor_bronze}
      - {table: polaris.alpha.qdi_apex.bbg_contact_mapping, alias: bbg_contact_mapping}
      - {table: polaris.beta.trusted.crm_plus.dim_emp_info, alias: dim_emp_info}
      - {table: polaris.beta.trusted.crm_plus.fact_original_bnp_participant_priority, alias: bnp_role_priority}





      - {table: polaris.beta.trusted.crm_plus.bbg_chat_interactions, alias: bbg_chat_interactions}




      - {table: polaris.beta.trusted.crm_plus.dim_client_info, alias: dim_client_info}


