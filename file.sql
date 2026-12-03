"""Check whether the BBG chat CSV exists in the DEV bucket.

Reads S3 settings from env vars (exported beforehand):
S3_DEV_BUCKET, S3_DEV_ENDPOINT, S3_DEV_ACCESS_KEY, S3_DEV_SECRET_KEY
"""
import os

import boto3
from botocore.config import Config

PREFIX = "raw_data_input/gmlabllm/"   # same prefix Nucleus/Core read from

s3 = boto3.client(
    "s3",
    endpoint_url=os.environ["S3_DEV_ENDPOINT"],
    aws_access_key_id=os.environ["S3_DEV_ACCESS_KEY"],
    aws_secret_access_key=os.environ["S3_DEV_SECRET_KEY"],
    # ECS needs path-style; skip the new default checksums ECS may not support
    config=Config(
        s3={"addressing_style": "path"},
        request_checksum_calculation="when_required",
        response_checksum_validation="when_required",
    ),
)

bucket = os.environ["S3_DEV_BUCKET"]
csv_files = []
for page in s3.get_paginator("list_objects_v2").paginate(Bucket=bucket, Prefix=PREFIX):
    for obj in page.get("Contents", []):
        if obj["Key"].lower().endswith(".csv"):
            csv_files.append(obj)

if not csv_files:
    print(f"NOT FOUND: no .csv under s3://{bucket}/{PREFIX}")
else:
    print(f"EXISTS: {len(csv_files)} csv file(s) under s3://{bucket}/{PREFIX}")
    for obj in sorted(csv_files, key=lambda o: o["Key"]):
        print(f"  {obj['Key']}  {obj['Size']:,} bytes  {obj['LastModified']:%Y-%m-%d %H:%M}")
    print(f"Core will read (latest by name): {sorted(o['Key'] for o in csv_files)[-1]}")