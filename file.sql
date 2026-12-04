"""One-shot login test for DEV Compass with the read-only account."""
import os

import oracledb

DSN = "eurvlid24548.xmp.net.intra:1521/1hvfr410"

# Single attempt on purpose: repeated bad logins can lock the account
conn = oracledb.connect(user="COMPASS_R", password=os.environ["COMPASS_DEV_PASS"], dsn=DSN)
cur = conn.cursor()

cur.execute("SELECT USER FROM dual")
print("LOGIN OK as:", cur.fetchone()[0])

# Can COMPASS_R see the COMPASS tables the pipeline reads?
cur.execute("SELECT COUNT(*) FROM all_tables WHERE owner = 'COMPASS'")
print("COMPASS tables visible:", cur.fetchone()[0])

conn.close()