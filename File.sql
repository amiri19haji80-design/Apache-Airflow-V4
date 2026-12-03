git fetch origin
git log --remotes --source --since="2026-11-17" --date=short --format="%h %ad %an %S %s" --name-only

git log --remotes --source -S "chat_unique_id" --date=short --format="%h %ad %an %S %s" --name-only