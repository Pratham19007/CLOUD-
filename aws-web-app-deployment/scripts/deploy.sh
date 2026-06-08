#!/bin/bash
set -e

# AWS Web Application Deployment Script
# This script initializes the Terraform backend and deploys the infrastructure

echo "=========================================="
echo "AWS Web Application Deployment"
echo "=========================================="

# Configuration
REGION="${AWS_REGION:-us-east-1}"
PROJECT_NAME="${PROJECT_NAME:-web-app}"
ENVIRONMENT="${ENVIRONMENT:-production}"
STATE_BUCKET="terraform-state-${PROJECT_NAME}-$(date +%s)"

echo "Region: $REGION"
echo "Project: $PROJECT_NAME"
echo "Environment: $ENVIRONMENT"

# Check if AWS CLI is installed
if ! command -v aws &> /dev/null; then
    echo "Error: AWS CLI is not installed"
    exit 1
fi

# Check if Terraform is installed
if ! command -v terraform &> /dev/null; then
    echo "Error: Terraform is not installed"
    exit 1
fi

# Create S3 bucket for Terraform state
echo "Creating S3 bucket for Terraform state..."
aws s3api create-bucket \
    --bucket $STATE_BUCKET \
    --region $REGION \
    --create-bucket-configuration LocationConstraint=$REGION 2>/dev/null || echo "Bucket already exists or error creating"

# Enable versioning
aws s3api put-bucket-versioning \
    --bucket $STATE_BUCKET \
    --versioning-configuration Status=Enabled \
    2>/dev/null || true

# Enable encryption
aws s3api put-bucket-encryption \
    --bucket $STATE_BUCKET \
    --server-side-encryption-configuration '{
        "Rules": [{
            "ApplyServerSideEncryptionByDefault": {
                "SSEAlgorithm": "AES256"
            }
        }]
    }' 2>/dev/null || true

# Create DynamoDB table for state locking
echo "Creating DynamoDB table for state locking..."
aws dynamodb create-table \
    --table-name terraform-lock \
    --attribute-definitions AttributeName=LockID,AttributeType=S \
    --key-schema AttributeName=LockID,KeyType=HASH \
    --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5 \
    --region $REGION 2>/dev/null || echo "Table already exists or error creating"

# Update main.tf with correct bucket name
echo "Updating Terraform configuration..."
sed -i "s/bucket         = \"terraform-state-bucket\"/bucket         = \"$STATE_BUCKET\"/" terraform/main.tf

# Initialize Terraform
echo "Initializing Terraform..."
cd terraform
terraform init -upgrade

# Plan deployment
echo "Planning deployment..."
terraform plan -out=tfplan \
    -var="aws_region=$REGION" \
    -var="project_name=$PROJECT_NAME" \
    -var="environment=$ENVIRONMENT"

# Apply deployment
echo "Applying infrastructure changes..."
terraform apply tfplan

echo "=========================================="
echo "Deployment completed successfully!"
echo "=========================================="

# Display outputs
terraform output
