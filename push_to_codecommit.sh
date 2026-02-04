#!/bin/bash

set -e

# Get repository URL from Terraform output
REPO_URL=$(cd iac/terraform && terraform output -raw codecommit_clone_url_http)
REPO_NAME=$(cd iac/terraform && terraform output -raw codecommit_repository_name)

echo "Setting up CodeCommit repository: $REPO_NAME"
echo "Repository URL: $REPO_URL"

git config credential.helper '!aws codecommit credential-helper $@'
git config credential.UseHttpPath true

# Configure CodeCommit remote
if git remote get-url origin-ccm 2>/dev/null; then
    git remote set-url origin-ccm $REPO_URL
else
    git remote add origin-ccm $REPO_URL
fi

# Push to CodeCommit
echo "Pushing to CodeCommit..."
git push -u origin-ccm main

echo "Code successfully pushed to CodeCommit repository: $REPO_NAME"
