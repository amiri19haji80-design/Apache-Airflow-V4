python - <<'EOF'
import os, boto3, urllib3
from botocore.config import Config
from concurrent.futures import ThreadPoolExecutor
urllib3.disable_warnings()

BUCKET = "fr-dev-s3-v2-factory"
PREFIXES = ["beta/trusted/crm_plus/bbg_chat_interactions/",
            "beta/post_trusted/interactions/crm_interactions/",
            "gamma/crm_interactions_gold/"]

s3 = boto3.client("s3", endpoint_url=os.environ["S3_DEV_ENDPOINT"],
                  aws_access_key_id=os.environ["S3_DEV_ACCESS_KEY"],
                  aws_secret_access_key=os.environ["S3_DEV_SECRET_KEY"], verify=False,
                  config=Config(request_checksum_calculation="when_required",
                                response_checksum_validation="when_required"))

def ls(p):
    return [o for pg in s3.get_paginator("list_objects_v2").paginate(Bucket=BUCKET, Prefix=p)
            for o in pg.get("Contents", [])]

apply = os.environ.get("CONFIRM") == "yes"
print("DELETE" if apply else "DRY RUN", BUCKET, "\n")
for p in PREFIXES:
    objs = ls(p)
    print(f"{len(objs):>7} objs  {sum(o['Size'] for o in objs) / 1024**3:8.2f} GiB  {p}")
    if not objs:
        print("          empty / not found, skipped")
        continue
    if apply:
        with ThreadPoolExecutor(16) as ex:
            list(ex.map(lambda o: s3.delete_object(Bucket=BUCKET, Key=o["Key"]), objs))
        print(f"          deleted {len(objs)} | left: {len(ls(p))}")
EOF