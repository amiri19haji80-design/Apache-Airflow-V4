cat > /tmp/expire.py <<'EOF'
import os, sys, time
from pyiceberg.catalog import load_catalog

E = os.environ
U = "http://polaris_polaris:8181/api/catalog"
cat = load_catalog("p", type="rest", uri=U, warehouse="data_factory",
    credential=E["POLARIS_CLIENT_ID"] + ":" + E["POLARIS_CLIENT_SECRET"],
    **{"oauth2-server-uri": U + "/v1/oauth/tokens", "scope": "PRINCIPAL_ROLE:ALL",
       "header.X-Iceberg-Access-Delegation": "",
       "s3.endpoint": E["S3_ENDPOINT"], "s3.access-key-id": E["S3_ACCESS_KEY"],
       "s3.secret-access-key": E["S3_SECRET_KEY"], "s3.region": "us-east-1"})

name, mode = sys.argv[1], sys.argv[2]
DAYS = 14
ident = tuple(name.split("."))
t = cat.load_table(ident)
plan_file = f"/tmp/plan_{name}.txt"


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
    drop = [s for s in md.snapshots if s not in keep]
    return keep, drop


if mode == "plan":
    keep, drop = split(t.metadata)
    ids = {str(s.snapshot_id) for s in drop}
    locks = cat.load_table(("core_meta", "pull_locks")).scan().to_arrow().to_pylist()
    hits = [r for r in locks if any(str(v) in ids for v in r.values())]
    cache = {}
    kept, gone = files_of(keep, t.io, cache), files_of(drop, t.io, cache)
    free = {p: n for p, n in gone.items() if p not in kept}
    open(plan_file, "w").write("\n".join(sorted(free)))
    cur = t.current_snapshot()
    print(f"{name}: rows {cur.summary.get('total-records')} | snapshots {len(t.metadata.snapshots)} "
          f"keep {len(keep)} expire {len(drop)} | refs {list(t.metadata.refs)}")
    print(f"locks on expired snapshots: {len(hits)} | files freed {len(free)} = {sum(free.values()) / 1024**3:.2f} GiB")

elif mode == "expire":
    keep, drop = split(t.metadata)
    before = t.current_snapshot()
    t.maintenance.expire_snapshots().by_ids([s.snapshot_id for s in drop]).commit()
    t = cat.load_table(ident)
    after = t.current_snapshot()
    print(f"snapshots now {len(t.metadata.snapshots)} | current same {before.snapshot_id == after.snapshot_id} "
          f"| rows {after.summary.get('total-records')} | refs {list(t.metadata.refs)}")

elif mode == "delete":
    plan = open(plan_file).read().split()
    live = set(files_of(t.metadata.snapshots, t.io, {}))
    todo = [p for p in plan if p not in live and p.startswith(t.metadata.location)]
    done = gone = 0
    for p in todo:
        try:
            t.io.delete(p)
            done += 1
        except FileNotFoundError:
            gone += 1
    print(f"plan {len(plan)} | still used {len(plan) - len(todo)} | deleted {done} | already gone {gone}")
EOF