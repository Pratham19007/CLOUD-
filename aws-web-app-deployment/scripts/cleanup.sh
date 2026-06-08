#!/bin/bash
set -e

# AWS Web Application Cleanup Script
# This script destroys all Terraform-managed infrastructure

echo "=========================================="
echo "AWS Web Application Cleanup"
echo "=========================================="

read -p "Are you sure you want to destroy all infrastructure? (yes/no): " confirm
if [ "$confirm" != "yes" ]; then
    echo "Cleanup cancelled"
    exit 0
fi

REGION="${AWS_REGION:-us-east-1}"
PROJECT_NAME="${PROJECT_NAME:-web-app}"

echo "Destroying infrastructure in $REGION..."
cd terraform
terraform destroy -var="aws_region=$REGION" -var="project_name=$PROJECT_NAME" -auto-approve

echo "=========================================="
echo "Cleanup completed!"
echo "=========================================="
