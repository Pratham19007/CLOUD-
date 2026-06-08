#!/bin/bash

# AWS Web App - Complete Setup Script
# This script automates the complete setup and deployment

set -e

echo "╔════════════════════════════════════════╗"
echo "║   AWS Web App Deployment Setup         ║"
echo "╚════════════════════════════════════════╝"
echo ""

# Check prerequisites
echo "Checking prerequisites..."
command -v aws >/dev/null 2>&1 || { echo "❌ AWS CLI not installed"; exit 1; }
command -v terraform >/dev/null 2>&1 || { echo "❌ Terraform not installed"; exit 1; }
echo "✓ AWS CLI found"
echo "✓ Terraform found"
echo ""

# Configure AWS
echo "Configuring AWS..."
read -p "Enter AWS Region (default: us-east-1): " region
region=${region:-us-east-1}
export AWS_REGION=$region

# Verify AWS credentials
if ! aws sts get-caller-identity >/dev/null 2>&1; then
    echo "❌ AWS credentials not configured"
    echo "Run: aws configure"
    exit 1
fi
echo "✓ AWS credentials verified"
echo ""

# Project configuration
read -p "Enter Project Name (default: web-app): " project_name
project_name=${project_name:-web-app}

read -p "Enter Environment (default: production): " environment
environment=${environment:-production}

echo ""
echo "Configuration Summary:"
echo "  Region: $region"
echo "  Project: $project_name"
echo "  Environment: $environment"
echo ""

read -p "Continue with deployment? (y/n) " -n 1 -r
echo ""
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Setup cancelled"
    exit 1
fi

# Create terraform.tfvars
echo ""
echo "Creating Terraform configuration..."
cat > terraform/terraform.tfvars << EOF
aws_region   = "$region"
project_name = "$project_name"
environment  = "$environment"
EOF
echo "✓ terraform.tfvars created"

# Initialize Terraform
echo ""
echo "Initializing Terraform..."
cd terraform
terraform init -upgrade
echo "✓ Terraform initialized"

# Validate
echo ""
echo "Validating configuration..."
terraform validate
echo "✓ Configuration valid"

# Plan
echo ""
echo "Planning deployment..."
terraform plan -out=tfplan
echo "✓ Plan created"

# Apply
echo ""
read -p "Apply infrastructure changes? (y/n) " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
    terraform apply tfplan
    echo "✓ Infrastructure deployed"
    
    # Get outputs
    echo ""
    echo "═══════════════════════════════════════"
    echo "Deployment Complete!"
    echo "═══════════════════════════════════════"
    terraform output
    
    ALB_DNS=$(terraform output -raw alb_dns_name)
    echo ""
    echo "📌 Application URL: http://$ALB_DNS"
    echo ""
    echo "Next steps:"
    echo "  1. Wait 2-3 minutes for instances to initialize"
    echo "  2. Visit http://$ALB_DNS in your browser"
    echo "  3. Test: curl http://$ALB_DNS/health"
    echo ""
    echo "To view logs:"
    echo "  aws logs tail /aws/ec2/$project_name/app --follow"
    echo ""
    echo "To destroy infrastructure:"
    echo "  make destroy"
else
    echo "Deployment cancelled"
    rm tfplan
fi

cd ..
