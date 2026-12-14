#!/bin/bash
# Part 3: build both Docker images and push them to Amazon ECR
# Usage: bash scripts/push_to_ecr.sh   (run from the project root, after "aws configure")
set -e

REGION="ap-south-1"
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
REGISTRY="$ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com"

# 1. Create the two ECR repositories (skip if they already exist)
for repo in aws-assign-backend aws-assign-frontend; do
  aws ecr describe-repositories --repository-names "$repo" --region "$REGION" >/dev/null 2>&1 ||
    aws ecr create-repository --repository-name "$repo" --region "$REGION" >/dev/null
done

# 2. Log Docker in to ECR
aws ecr get-login-password --region "$REGION" | docker login --username AWS --password-stdin "$REGISTRY"

# 3. Build, tag and push the backend image
docker build -t aws-assign-backend ./backend
docker tag aws-assign-backend:latest "$REGISTRY/aws-assign-backend:latest"
docker push "$REGISTRY/aws-assign-backend:latest"

# 4. Build, tag and push the frontend image
docker build -t aws-assign-frontend ./frontend
docker tag aws-assign-frontend:latest "$REGISTRY/aws-assign-frontend:latest"
docker push "$REGISTRY/aws-assign-frontend:latest"

aws ecr list-images --repository-name aws-assign-backend --region "$REGION"
aws ecr list-images --repository-name aws-assign-frontend --region "$REGION"
