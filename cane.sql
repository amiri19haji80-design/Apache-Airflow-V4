PHASE 2 - Column mapping. Follow EXACTLY. Do NOT rebuild the .tdsx in this phase.

Inputs: same folder, same files. Inputs stay READ-ONLY.
Outputs (create only these): map2.py, mapping_v2.csv, report2.md

STEP 1 - Custom SQL aliases
- Take the full custom SQL text from 1.0's <relation type='text'>.
- Write it to file custom_sql_1_0.sql (as-is).
- Parse every "<expression> AS <alias>" in the SELECT list (aliases may be quoted with " or `). Build alias -> source column name.

STEP 2 - Re-match every 1.0 column to 2.0 columns, in this order. Stop at the first tier that matches:
  T1 exact remote-name
  T2 case-insensitive remote-name
  T3 normalized: lowercase, replace every non-alphanumeric char with _, collapse repeated _, strip leading/trailing _
  T4 custom SQL alias: use STEP 1 to get the source column, then apply T1-T3 on the source column
  T5 1.0 caption (if any) normalized with T3 rule vs 2.0 remote-name
  Otherwise UNMAPPED.
- If one 1.0 column matches 2+ 2.0 columns, mark AMBIGUOUS and list candidates. Do not pick.

STEP 3 - Write mapping_v2.csv with columns:
  v1_local_name, v1_remote_name, v1_caption, v1_type, v2_remote_name, v2_type, tier (T1..T5/UNMAPPED/AMBIGUOUS), type_changed (yes/no)

STEP 4 - Write report2.md with EXACTLY these sections and print it to screen:
  ## A. Counts per tier (T1, T2, T3, T4, T5, AMBIGUOUS, UNMAPPED)
  ## B. Still UNMAPPED: one line each: v1_local_name | v1_caption | source expression from custom SQL (if any)
  ## C. AMBIGUOUS: one line each with candidates
  ## D. Type changes: one line each: v1 name | v1 type -> v2 type
  ## E. Fields used by the 9 calcs and 2 filters: for each referenced field: v1 name -> v2 name (or UNMAPPED)
  ## F. Full formula text of the 9 calculated fields (name + caption + formula)
  ## G. Full definition of the 2 datasource filters
  ## H. The 7 permission/user columns: v1 name -> v2 name (or UNMAPPED)
  ## I. 2.0 columns with NO 1.0 match (names only, one per line)
Keep it compact. STOP after STEP 4.