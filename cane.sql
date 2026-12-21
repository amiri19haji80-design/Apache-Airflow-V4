Get-Process git -ErrorAction SilentlyContinue
Remove-Item .git\refs\heads\hotfix\crm-sync-prd.lock -ErrorAction SilentlyContinue
git switch fix/crm-nucleus-sync-1218
git branch -D hotfix/crm-sync-prd hotfix/crm-union-fix
git push origin --delete hotfix/crm-union-fix