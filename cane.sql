Good. One change: for the 4 KDM-branch flag columns (is_contact_kdm, is_contact_kdm_m360, is_contact_c_suits, is_contact_kdm_solution) use
UPPER(CAST(k.<col> AS STRING)) AS <col>
instead of CAST(k.<col> AS STRING), so the values are 'TRUE'/'FALSE' like the main branch (NULL stays NULL).
Then give me the final report table (column #, name, main type, old -> new) and confirm 162 columns in all 4 branches.