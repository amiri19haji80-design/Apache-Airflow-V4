cat > /tmp/expire_batch.py <<'EOF'
import os, sys, time
from concurrent.futures import ThreadPoolExecutor
from pyiceberg.catalog import load_catalog

E = os.environ
U = "http://polaris_polaris:8181/api/catalog"
cat = load_catalog("p", type="rest", uri=U, warehouse="data_factory",
    credential=E["POLARIS_CLIENT_ID"] + ":" + E["POLARIS_CLIENT_SECRET"],
    **{"oauth2-server-uri": U + "/v1/oauth/tokens", "scope": "PRINCIPAL_ROLE:ALL",
       "header.X-Iceberg-Access-Delegation": "",
       "s3.endpoint": E["S3_ENDPOINT"], "s3.access-key-id": E["S3_ACCESS_KEY"],
       "s3.secret-access-key": E["S3_SECRET_KEY"], "s3.region": "us-east-1"})

DAYS = 14
TABLES = [
    "gamma.client_contribution_event_driven",
    "beta.trusted.rates_all_bare",
    "beta.trusted.cc_with_budget",
    "gamma.rates_all",
    "gamma.legacy.rates_core",
    "gamma.crm_interactions_gold",
]
mode = sys.argv[1]
only = sys.argv[2:] or TABLES


def files_of(snaps, io, cache):
    out = {}
    for s in snaps:
        out[s.manifest_list] = 0
        for m in s.manifests(io):
            out[m.manifest_path] = m.manifest_length
            if m.manifest_path not in cache:
                cache[m.manifest_path] = {e.data_file.file_path: e.data_file.file_size_in_bytes
                                          for e in m.fetch_manifest_entry(io, discard_deleted=False)}
            out.update(cache[m.manifest_path])
    return out


def split(md):
    cut = (time.time() - DAYS * 86400) * 1000
    refs = {r.snapshot_id for r in md.refs.values()}
    keep = [s for s in md.snapshots if s.timestamp_ms >= cut or s.snapshot_id in refs]
    return keep, [s for s in md.snapshots if s not in keep]


locks = cat.load_table(("core_meta", "pull_locks")).scan().to_arrow().to_pylist()

for name in only:
    t = cat.load_table(tuple(name.split(".")))
    keep, drop = split(t.metadata)
    ids = {str(s.snapshot_id) for s in drop}
    hits = [r for r in locks if any(str(v) in ids for v in r.values())]
    cache = {}
    kept, gone = files_of(keep, t.io, cache), files_of(drop, t.io, cache)
    free = {p: n for p, n in gone.items() if p not in kept}
    cur = t.current_snapshot()
    rows = cur.summary.get("total-records") if cur else None
    print(f"\n== {name}: rows {rows} | snaps {len(t.metadata.snapshots)} keep {len(keep)} "
          f"expire {len(drop)} | refs {list(t.metadata.refs)} | locks {len(hits)} "
          f"| frees {len(free)} files = {sum(free.values()) / 1024**3:.2f} GiB")

    if mode != "apply":
        continue
    if hits or not drop:
        print("   SKIP (locks or nothing to expire)")
        continue

    t.maintenance.expire_snapshots().by_ids([s.snapshot_id for s in drop]).commit()
    t = cat.load_table(tuple(name.split(".")))
    after = t.current_snapshot()
    if after.snapshot_id != cur.snapshot_id or after.summary.get("total-records") != rows:
        print("   STOP: current snapshot or row count changed, not deleting")
        continue

    live = set(files_of(t.metadata.snapshots, t.io, {}))
    todo = [p for p in free if p not in live and p.startswith(t.metadata.location)]
    done, missing = [0], [0]

    def rm(p):
        try:
            t.io.delete(p); done[0] += 1
        except FileNotFoundError:
            missing[0] += 1

    with ThreadPoolExecutor(8) as ex:
        list(ex.map(rm, todo))
    print(f"   expired {len(drop)} | still used {len(free) - len(todo)} | deleted {done[0]} | already gone {missing[0]}")
EOF