Small one: add Python cache files to the repo's root .gitignore so they never show up in PRs.
Add these two lines (if they're not already there), and change nothing else:
__pycache__/
*.pyc
Then tell me if any other __pycache__ folders or .pyc files exist in the repo (just list them, don't delete anything, no git commands).