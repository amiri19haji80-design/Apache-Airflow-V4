python - <<'EOF'
import os, boto3, urllib3
from botocore.config import Config
from concurrent.futures import ThreadPoolExecutor
urllib3.disable_warnings()

BUCKET = "fr-dev-s3-v2-factory"
FOLDERS = ["gamma/data_quality_crm_interactions_gold/"]

s3 = boto3.client("s3", endpoint_url=os.environ["S3_DEV_ENDPOINT"],
                  aws_access_key_id=os.environ["S3_DEV_ACCESS_KEY"],
                  aws_secret_access_key=os.environ["S3_DEV_SECRET_KEY"], verify=False,
                  config=Config(request_checksum_calculation="when_required",
                                response_checksum_validation="when_required"))

for f in FOLDERS:
    objs = [o for p in s3.get_paginator("list_objects_v2").paginate(Bucket=BUCKET, Prefix=f)
            for o in p.get("Contents", [])]
    print(f"{len(objs):>7} objs  {sum(o['Size'] for o in objs) / 1024**3:8.2f} GiB  {f}")
    if os.environ.get("CONFIRM") == "yes":
        with ThreadPoolExecutor(16) as ex:
            list(ex.map(lambda o: s3.delete_object(Bucket=BUCKET, Key=o["Key"]), objs))
        left = s3.list_objects_v2(Bucket=BUCKET, Prefix=f, MaxKeys=1).get("KeyCount", 0)
        print(f"deleted {len(objs)} from {f}  (left: {left})")
    else:
        print("dry run, nothing deleted (rerun with CONFIRM=yes)")
EOF