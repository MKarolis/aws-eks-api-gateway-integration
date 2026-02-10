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
if git remote get-url origin-ccm2 2>/dev/null; then
    git remote set-url origin-ccm2 $REPO_URL
else
    git remote add origin-ccm2 $REPO_URL
fi

# Push to CodeCommit
echo "Pushing to CodeCommit..."
git push -u origin-ccm2 main

echo "Code successfully pushed to CodeCommit repository: $REPO_NAME"
