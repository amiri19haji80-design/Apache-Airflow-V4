UNION type error again in projects/interactions/sql/gamma/crm_interactions.sql. Column 91 is fixed; Spark now fails with:
[INCOMPATIBLE_COLUMN_TYPE] UNION can only be performed on tables with compatible column types. The 94th column of the second table ... (exact types unknown).

Context: Spark 4 no longer auto-converts types in UNION (Nucleus' older Spark did). The KDM List branch was ported from Nucleus and relies on that, so there are probably more columns like this. I want ONE full pass so we don't fix them one by one.

Please:
1. Tell me which column is number 94 (name + expression in every branch).
2. For EVERY column position, compare the KDM List, Bridge and BBG branch expression with the MAIN branch expression.
3. Wherever a non-main branch is not plain NULL and its type could differ from the main branch (boolean vs string, TRUE/FALSE vs 'TRUE'/'FALSE' or 'Y'/'N', date vs timestamp, int vs bigint/double/string, number vs string), wrap the non-main expression in CAST(<expr> AS <main branch type>) and keep the alias. The main branch defines the types; never change it.
4. To get the main branch type of a column, follow it to its source SQL in projects/interactions/sql/ (e.g. fact_all_interactions, fact_contact_participants_list, dim_* files). If you really can't tell, say so in the report instead of guessing.
5. Keep the existing Bridge CAST(... AS DATE) lines and the plain NULLs as they are.
6. Confirm all 4 branches still have 162 columns, same order and aliases.

No git commands, only this one file.
Report as a short table: column #, name, main type, old expression (which branch), new expression. Plus any column you weren't sure about.