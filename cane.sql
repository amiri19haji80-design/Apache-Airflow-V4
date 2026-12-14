PREFIX="gamma/interactions/crm_interactions_gold/" python - <<'EOF'
import os, boto3, urllib3
from botocore.config import Config
from concurrent.futures import ThreadPoolExecutor
urllib3.disable_warnings()

BUCKET = "fr-dev-s3-v2-factory"
PARENT = "gamma/interactions/"
PREFIX = os.environ["PREFIX"]
# Tables still registered in Polaris: these must never be touched
KEEP = {"contact_coverage_with_refog_gold", "crm_interactions_last_meeting_gold",
        "crm_interactions_partitioned_gold", "crm_smart_actions_gold"}

if not PREFIX.startswith(PARENT) or not PREFIX.endswith("/") or PREFIX[len(PARENT):-1] in KEEP:
    raise SystemExit(f"refusing prefix '{PREFIX}'")

s3 = boto3.client("s3", endpoint_url=os.environ["S3_DEV_ENDPOINT"],
                  aws_access_key_id=os.environ["S3_DEV_ACCESS_KEY"],
                  aws_secret_access_key=os.environ["S3_DEV_SECRET_KEY"], verify=False,
                  config=Config(request_checksum_calculation="when_required",
                                response_checksum_validation="when_required"))

def ls(prefix):
    return [o for p in s3.get_paginator("list_objects_v2").paginate(Bucket=BUCKET, Prefix=prefix)
            for o in p.get("Contents", [])]

print(f"folders under {PARENT}:")
for cp in s3.list_objects_v2(Bucket=BUCKET, Prefix=PARENT, Delimiter="/").get("CommonPrefixes", []):
    name = cp["Prefix"][len(PARENT):-1]
    tag = ">> TARGET" if cp["Prefix"] == PREFIX else ("keep (in Polaris)" if name in KEEP else "not in Polaris")
    print(f"  {tag:18} {cp['Prefix']}")

objs = ls(PREFIX)
print(f"\n{len(objs)} objects, {sum(o['Size'] for o in objs) / 1024**3:.2f} GiB under {PREFIX}")

if os.environ.get("CONFIRM") != "yes":
    raise SystemExit("dry run, nothing deleted")

with ThreadPoolExecutor(16) as ex:
    list(ex.map(lambda o: s3.delete_object(Bucket=BUCKET, Key=o["Key"]), objs))
print(f"deleted {len(objs)} | left under {PREFIX}: {len(ls(PREFIX))}")
EOF