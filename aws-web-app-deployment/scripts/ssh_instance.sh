#!/bin/bash

# SSH into EC2 instance
# Usage: ./ssh_instance.sh <instance-id>

if [ -z "$1" ]; then
    echo "Usage: $0 <instance-id>"
    echo "Example: $0 i-1234567890abcdef0"
    exit 1
fi

INSTANCE_ID=$1
REGION="${AWS_REGION:-us-east-1}"

# Get instance IP
IP=$(aws ec2 describe-instances \
    --instance-ids $INSTANCE_ID \
    --region $REGION \
    --query 'Reservations[0].Instances[0].PrivateIpAddress' \
    --output text)

if [ -z "$IP" ]; then
    echo "Error: Could not find instance $INSTANCE_ID"
    exit 1
fi

echo "Connecting to instance $INSTANCE_ID at $IP"
# Note: Requires EC2 Instance Connect endpoint or Systems Manager Session Manager
aws ssm start-session --target $INSTANCE_ID --region $REGION
