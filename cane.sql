READ-ONLY task. Do not modify any file. Use a small Python script (stdlib only).
Files: interactions_1_0.tds and interactions_2_0_full.tds in this folder.

For EACH file print:
1. For every <filter> element: full ancestor path (tag names from root), its index among its parent's children, the tag of the previous sibling and the next sibling, and the element's full XML.
2. Every element (any tag) whose attributes contain the text "CIA Permission - client_id (copy)" or "keep_duplicates" or "Keep Duplicates?", EXCLUDING <calculation> formulas. Print: tag, ancestor path, all attributes.
3. The ordered list of tag names of the direct children of the top-level <datasource> element (just names, in order).

Print file 1 results, then file 2 results, clearly separated. STOP.