#!/bin/bash

# Check application health
# This script checks the health of the deployed application

REGION="${AWS_REGION:-us-east-1}"
PROJECT_NAME="${PROJECT_NAME:-web-app}"

echo "Checking application health..."

# Get ALB DNS name from Terraform output
cd terraform
ALB_DNS=$(terraform output -raw alb_dns_name 2>/dev/null || echo "")

if [ -z "$ALB_DNS" ]; then
    echo "Error: Could not get ALB DNS name"
    exit 1
fi

echo "Application URL: http://$ALB_DNS"

# Check application status
echo "Checking application response..."
HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://$ALB_DNS/)

if [ "$HTTP_STATUS" = "200" ]; then
    echo "✓ Application is healthy (HTTP $HTTP_STATUS)"
else
    echo "✗ Application returned HTTP $HTTP_STATUS"
fi

# Get instance information
echo ""
echo "Instance Information:"
cd ..
aws ec2 describe-instances \
    --filters "Name=tag:Name,Values=${PROJECT_NAME}-app-*" \
    --region $REGION \
    --query 'Reservations[*].Instances[*].[InstanceId,State.Name,PrivateIpAddress,PublicIpAddress]' \
    --output table

# Get CloudWatch metrics
echo ""
echo "Recent CloudWatch Metrics:"
aws cloudwatch list-metrics \
    --namespace AWS/ApplicationELB \
    --region $REGION \
    --output table
