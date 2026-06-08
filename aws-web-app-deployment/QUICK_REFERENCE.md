# Quick Reference

## Deployment Commands

### Option 1: Using Makefile (Recommended)
```bash
make deploy    # Deploy infrastructure
make health    # Check health
make destroy   # Cleanup
make help      # Show all commands
```

### Option 2: Using Terraform directly
```bash
cd terraform
terraform init
terraform plan
terraform apply
```

### Option 3: Using setup script
```bash
bash scripts/setup.sh
```

## Access Application

```bash
# Get URL
terraform output alb_dns_name

# Test health
curl http://<alb-dns>/health

# Get status
curl http://<alb-dns>/api/status

# List S3 objects
curl http://<alb-dns>/api/s3/objects
```

## View Logs

```bash
# Application logs
aws logs tail /aws/ec2/web-app/app --follow

# System logs
aws logs tail /aws/ec2/web-app/system --follow

# AWS CLI logs
export AWS_DEBUG=1
```

## Monitor Infrastructure

```bash
# View instances
aws ec2 describe-instances --filters "Name=tag:Project,Values=web-app"

# View ALB
aws elbv2 describe-load-balancers --names web-app-alb

# View target health
aws elbv2 describe-target-health --target-group-arn <arn>

# View CloudWatch metrics
aws cloudwatch list-metrics --namespace AWS/ApplicationELB
```

## Manage State

```bash
# View current state
terraform show

# List resources
terraform state list

# Show specific resource
terraform state show aws_instance.app[0]

# Refresh state
terraform refresh
```

## Troubleshooting

```bash
# Enable debug logging
export TF_LOG=DEBUG
export TF_LOG_PATH=terraform.log

# Validate configuration
terraform validate

# Format code
terraform fmt -recursive

# Check state for issues
terraform state list

# Refresh state
terraform refresh

# Force unlock if stuck
terraform force-unlock <lock-id>
```

## Scaling

```bash
# Scale up to 4 instances
terraform apply -var="instance_count=4"

# Scale down to 1
terraform apply -var="instance_count=1"
```

## Update Configuration

```bash
# Change instance type
terraform apply -var="instance_type=t3.large"

# Enable SSL
terraform apply -var="enable_ssl=true"

# Update all variables from file
terraform apply -var-file="terraform.tfvars"
```

## Cleanup

```bash
# Destroy with confirmation
terraform destroy

# Destroy without confirmation
terraform destroy -auto-approve

# Or use script
bash scripts/cleanup.sh

# Or use Makefile
make destroy
```

## Environment Variables

```bash
export AWS_REGION=us-east-1
export AWS_PROFILE=default
export TF_LOG=INFO
export TF_INPUT=false
```

## Common Issues

**Issue**: Terraform lock timeout
```bash
terraform force-unlock <lock-id>
```

**Issue**: S3 access denied
```bash
# Check IAM policy attached to EC2 role
aws iam get-role-policy --role-name web-app-ec2-role --policy-name web-app-s3-access
```

**Issue**: Instances not healthy
```bash
# Check instance
aws ec2 describe-instances --instance-ids <id>

# Check target health
aws elbv2 describe-target-health --target-group-arn <arn>

# View user data logs
aws ec2-instance-connect open-tunnel --instance-id <id>
# Then: tail -f /var/log/user-data.log
```

**Issue**: High costs
```bash
# Check running instances
aws ec2 describe-instances --filters "Name=instance-state-name,Values=running"

# Check EBS volumes
aws ec2 describe-volumes --filters "Name=status,Values=in-use"

# Scale down
terraform apply -var="instance_count=1"
```

## Useful Links

- [AWS Documentation](https://docs.aws.amazon.com/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS CLI Reference](https://docs.aws.amazon.com/cli/latest/reference/)
- [CloudWatch Logs Insights](https://docs.aws.amazon.com/AmazonCloudWatch/latest/logs/CWL_QuerySyntax.html)
- [AWS Well-Architected Framework](https://aws.amazon.com/architecture/well-architected/)
