SELECT
  count() AS total,
  countIf(employee_nt_login != '') AS has_emp_login,
  countIf(user_supervisors_supervisor != '') AS has_supervisor,
  countIf(m360_employee_ntlogin != '') AS has_m360_emp,
  countIf(m360_manager_ntlogin != '') AS has_m360_mgr,
  countIf(m360_exco_ntlogin != '') AS has_m360_exco,
  uniqExact(upper(employee_nt_login)) AS distinct_logins,
  toString(groupArray(5)(employee_nt_login)) AS sample_logins
FROM gamma.crm_interactions_gold
WHERE keep_duplicates = 0