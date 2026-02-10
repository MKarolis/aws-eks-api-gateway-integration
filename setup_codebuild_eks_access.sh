#!/bin/bash

set -e

export AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
CODEBUILD_ROLE="arn:aws:iam::${AWS_ACCOUNT_ID}:role/claims-app-codebuild-role"

echo "Granting CodeBuild role access to EKS cluster..."

# Check if role already exists in aws-auth
if kubectl get configmap aws-auth -n kube-system -o yaml | grep -q "claims-app-codebuild-role"; then
    echo "CodeBuild role already has access to EKS"
    exit 0
fi

# Create a patch file
cat > /tmp/aws-auth-patch.yaml << EOF
data:
  mapRoles: |
    - rolearn: ${CODEBUILD_ROLE}
      username: codebuild
      groups:
        - system:masters
EOF

# Apply the patch
kubectl patch configmap aws-auth -n kube-system --patch-file /tmp/aws-auth-patch.yaml

echo "CodeBuild role granted access to EKS cluster"

