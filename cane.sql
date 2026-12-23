SELECT
  countIf(employee_name IS NULL) AS null_emp_rows,
  countIf(employee_name IS NULL AND adage_current_valid_to = toDate32('2099-01-01') AND disabled = 'N') AS null_emp_would_be_active,
  countIf(call_id IS NULL) AS null_call_id_rows
FROM gamma.crm_interactions_gold
WHERE keep_duplicates = 0