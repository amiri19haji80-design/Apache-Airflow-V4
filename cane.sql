cd C:\Users\h95527\tableau_i20



ROLE: You are converting a Tableau data source from Presto to ClickHouse. Follow the steps EXACTLY in order. Do not skip steps. Do not improvise extra work.

FOLDER: C:\Users\h95527\tableau_i20

INPUT FILES (READ-ONLY: never modify, move, rename or delete them):
- interactions_1_0.tds   -> Tableau data source "Interactions" 1.0. Presto connection, Extract. This is the SOURCE OF LOGIC.
- interactions_2_0.tdsx  -> Tableau data source "Interactions 2.0". ClickHouse JDBC, Live, table gamma.crm_interactions_gold. This is the SOURCE OF CONNECTION.

OUTPUT FILES (create only these, in the same folder):
- convert.py                  -> the Python script that does all the work
- mapping.csv                 -> full column mapping table
- report.md                   -> the final report (format defined in STEP 9)
- interactions_2_0_full.tds   -> the converted data source XML
- interactions_2_0_full.tdsx  -> zip containing ONLY interactions_2_0_full.tds

HARD RULES:
1. Write ONE Python script (convert.py) using only the Python standard library (zipfile, xml.etree.ElementTree, csv, re). Run it. If it fails, fix the script and rerun. Do not edit XML by hand.
2. No git. No network. No publishing. No installing packages.
3. NEVER guess a field mapping. If a column cannot be matched with certainty, list it as UNMAPPED.
4. Preserve XML namespaces. Before parsing, register every xmlns found in the files with ET.register_namespace (Tableau uses xmlns:user='http://www.tableausoftware.com/xml/user' and attributes like _.fcp.*). After writing, re-parse the output to confirm it is valid XML.

STEP 1 - Read inputs
- Unzip interactions_2_0.tdsx into folder work_2_0 and find the single .tds inside.
- Parse both .tds files.

STEP 2 - Inventory 1.0 (count AND list names for each):
  a. Calculated fields: <column> elements that contain a <calculation> with a formula attribute (exclude parameters).
  b. Parameters: <column> elements with attribute param-domain-type.
  c. Datasource filters: <filter> elements directly under the datasource.
  d. Groups: <group> elements.
  e. Sets: columns/groups that are sets.
  f. Bins: calculations with class='bin' or bin attributes.
  g. Hierarchies: <drill-path> elements.
  h. Folders: <folder> elements.
  i. Aliases: <aliases> or <alias> elements.
  j. Renamed fields: <column> with a caption attribute that differs from the name.
  k. Hidden fields: <column hidden='true'>.
  l. Default formats / sorts: columns with default-format or <sort> definitions.
  m. Extract: does an <extract> element exist? yes/no.
  n. Relation: print the <relation> elements of 1.0: type (table / join / text = custom SQL / union), table names, join clauses. If custom SQL exists, print the FULL SQL text.

STEP 3 - Inventory 2.0
- Print its connection class, server, dbname, and relation table.
- List all columns from its <metadata-records> with remote-name, local-name, local-type.

STEP 4 - Column mapping (1.0 -> 2.0)
- For each 1.0 <metadata-record class='column'>, find the 2.0 column:
  1st: exact remote-name match.
  2nd: case-insensitive remote-name match.
  Otherwise: UNMAPPED.
- Write mapping.csv with columns: v1_remote_name, v1_local_name, v1_type, v2_remote_name, v2_local_name, v2_type, match_kind (exact / case / UNMAPPED), type_changed (yes/no).

STEP 5 - PERMISSIONS / SECURITY scan (report only, do not change anything)
Search the ENTIRE 1.0 .tds text and list every hit with the field name / element and the exact formula or SQL snippet:
  a. User functions in any formula or filter: USERNAME(, ISMEMBEROF(, FULLNAME(, ISFULLNAME(, ISUSERNAME(, USERDOMAIN(, USERATTRIBUTE(, USERATTRIBUTEINCLUDES(
  b. Datasource filters (<filter>) that reference a field from (a).
  c. Joins or tables in <relation> whose name contains (case-insensitive): entitle, security, secur, access, perm, rls, user, auth, acl, visib.
  d. Custom SQL or initial SQL containing: [TableauServerUser], [TableauServerUserFull], current_user, session_user.
  e. Any <connection> attribute or element named initial-sql or one-time-sql: print its full text.
  f. Any column whose name or caption contains: user, access, perm, entitle, security, visib, allowed, restrict.
Then write a 3-line conclusion: is row-level security present in 1.0? If yes, which mechanism (user-function calc filter / entitlement table join / custom SQL / none found)?

STEP 6 - Build interactions_2_0_full.tds
- Start from a copy of 2.0's .tds. Keep its <connection>, <relation> and <metadata-records> EXACTLY as they are.
- Copy into it every item found in STEP 2 a-l from 1.0.
- In every copied formula, filter, group, set, hierarchy and folder, rewrite field references [v1_local_name] to [v2_local_name] using mapping.csv (only for matched rows).
- Keep calculated field internal names unchanged (e.g. name='[Calculation_123...]') so calcs that reference other calcs still work.
- Do NOT add any <extract> element.
- Set the datasource caption to: Interactions 2.0

STEP 7 - Flags (report only)
List:
  a. Formulas using RAWSQL_ functions or any Presto SQL text.
  b. Formulas / filters referencing an UNMAPPED column.
  c. Formulas that reference a column whose type changed (from mapping.csv type_changed=yes), especially boolean -> string.

STEP 8 - Validation
  a. Re-parse interactions_2_0_full.tds: valid XML yes/no.
  b. For every [field] referenced in every formula and filter in the output, check it exists as a column or calc in the output. List any missing.
  c. Counts table: for each item type a-l, 1.0 count vs output count. Any difference must be explained.
  d. Zip interactions_2_0_full.tds alone into interactions_2_0_full.tdsx. Confirm the zip contains exactly 1 file.

STEP 9 - Write report.md with EXACTLY these sections, in this order, and print it to the screen:
  ## A. 1.0 relation and extract   (STEP 2 m-n)
  ## B. 2.0 connection             (STEP 3, no column list)
  ## C. Counts table               (STEP 8c)
  ## D. Unmapped columns           (from mapping.csv, full list)
  ## E. Type changes               (from mapping.csv, full list)
  ## F. Permissions / security     (STEP 5, all hits + conclusion)
  ## G. Flagged formulas           (STEP 7, full list with formula text)
  ## H. Validation                 (STEP 8 a, b, d)
  ## I. Calculated field and parameter names (names only, one per line)
Keep it compact. Do not print the full mapping table in the report.

STOP after STEP 9. Do not do anything else.