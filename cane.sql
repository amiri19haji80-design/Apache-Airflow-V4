git fetch origin
git switch -C hotfix/crm-union-fix origin/master
git cherry-pick 8f8696e
git status
git push -u origin hotfix/crm-union-fix --force-with-lease