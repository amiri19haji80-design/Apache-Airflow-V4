cd ~/work/core
grep -rn "settings_from_mapping\|build_boto_client" src/core --include=*.py | grep -v test | grep -v "engines/s3_clients.py"