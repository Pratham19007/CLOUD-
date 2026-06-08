# AWS Deployment Guide

## Prerequisites Checklist

- [ ] AWS Account with billing enabled
- [ ] AWS CLI installed and configured
- [ ] Terraform installed (v1.0+)
- [ ] Git installed
- [ ] SSH key pair created in AWS
- [ ] IAM user with appropriate permissions

## Step-by-Step Deployment

### Step 1: Prepare Environment

```bash
# Clone or download the project
cd aws-web-app-deployment

# Set AWS region
export AWS_REGION=us-east-1

# Verify AWS CLI
aws sts get-caller-identity
```

### Step 2: Initialize Terraform

```bash
cd terraform

# Download required providers
terraform init

# Validate configuration
terraform validate
```

### Step 3: Review Infrastructure Plan

```bash
# Generate and review deployment plan
terraform plan -out=tfplan

# Review the plan output carefully before proceeding
```

### Step 4: Deploy Infrastructure

```bash
# Apply the planned changes
terraform apply tfplan

# Wait for completion (typically 10-15 minutes)
```

### Step 5: Verify Deployment

```bash
# Get output values
terraform output

# Save important values
terraform output alb_dns_name > ../alb_dns.txt
terraform output s3_bucket_name > ../s3_bucket.txt
```

### Step 6: Access Application

```bash
# Get ALB DNS name
ALB_DNS=$(terraform output -raw alb_dns_name)

# Test health endpoint
curl http://$ALB_DNS/health

# Open in browser
# http://$ALB_DNS
```

## Configuration Examples

### Production Deployment

Create `terraform.tfvars`:

```hcl
aws_region       = "us-east-1"
project_name     = "web-app-prod"
environment      = "production"
instance_type    = "t3.large"
instance_count   = 3
vpc_cidr         = "10.0.0.0/16"
enable_ssl       = true
```

Deploy:
```bash
terraform apply -var-file="terraform.tfvars"
```

### Development Deployment

Create `terraform.tfvars`:

```hcl
aws_region       = "us-east-1"
project_name     = "web-app-dev"
environment      = "development"
instance_type    = "t3.micro"
instance_count   = 1
vpc_cidr         = "10.1.0.0/16"
```

Deploy:
```bash
terraform apply -var-file="terraform.tfvars"
```

## Monitoring Setup

### Enable VPC Flow Logs

```bash
aws ec2 create-flow-logs \
  --resource-type VPC \
  --resource-ids <vpc-id> \
  --traffic-type ALL \
  --log-destination-type cloud-watch-logs \
  --log-group-name /aws/vpc/flowlogs \
  --deliver-logs-permission-role-arn arn:aws:iam::<account-id>:role/vpc-flow-logs-role
```

### Set Up Billing Alerts

```bash
# Enable detailed billing
aws ce create-cost-category-definition ...

# Set budget alert
aws budgets create-budget ...
```

## Updating Resources

### Change Instance Type

```bash
# Update variables
terraform plan -var="instance_type=t3.xlarge"

# Review changes
terraform apply
```

### Scale Up Instances

```bash
# Increase instance count
terraform apply -var="instance_count=4"
```

## Disaster Recovery

### Backup State

```bash
# Backup Terraform state
cp terraform/terraform.tfstate terraform/terraform.tfstate.backup
aws s3 cp terraform/terraform.tfstate s3://my-backup-bucket/
```

### Restore from Backup

```bash
# Restore state
cp terraform/terraform.tfstate.backup terraform/terraform.tfstate
terraform refresh
```

## Cost Analysis

### View AWS Costs

```bash
aws ce get-cost-and-usage \
  --time-period Start=2024-01-01,End=2024-01-31 \
  --granularity MONTHLY \
  --metrics "UnblendedCost" \
  --group-by Type=DIMENSION,Key=SERVICE
```

### Estimate Costs

Use AWS Pricing Calculator:
- https://calculator.aws/

## Optimization Tips

1. **Right-size instances**: Monitor CPU/memory usage
2. **Auto-scaling**: Set up based on demand
3. **Reserved Instances**: For predictable workloads
4. **Spot Instances**: For non-critical workloads
5. **S3 Lifecycle**: Archive old objects to Glacier
6. **CloudWatch**: Remove unused alarms

## Troubleshooting

### Common Issues

**Issue**: Terraform state lock conflict
```bash
terraform force-unlock <lock-id>
```

**Issue**: EC2 instances not passing health checks
```bash
aws ec2 describe-instances --instance-ids <id>
aws elbv2 describe-target-health --target-group-arn <arn>
```

**Issue**: S3 access denied
```bash
# Check IAM role policy
aws iam get-role-policy --role-name web-app-ec2-role --policy-name web-app-s3-access
```

**Issue**: High CPU usage
```bash
# Check CloudWatch metrics
aws cloudwatch get-metric-statistics \
  --namespace AWS/EC2 \
  --metric-name CPUUtilization \
  --dimensions Name=InstanceId,Value=<instance-id>
```

## Maintenance Tasks

### Weekly
- [ ] Review CloudWatch alarms
- [ ] Check S3 bucket usage
- [ ] Review application logs

### Monthly
- [ ] Update AMI to latest
- [ ] Review security groups
- [ ] Analyze costs
- [ ] Test disaster recovery

### Quarterly
- [ ] Security audit
- [ ] Performance review
- [ ] Update dependencies
- [ ] Review architecture

## Advanced Topics

### Multi-Region Deployment

```hcl
provider "aws" {
  alias  = "us-west-2"
  region = "us-west-2"
}

resource "aws_instance" "app_west" {
  provider = aws.us-west-2
  # ... configuration
}
```

### Auto-Scaling

```hcl
resource "aws_autoscaling_group" "app" {
  min_size         = 2
  max_size         = 6
  desired_capacity = 3
  # ... configuration
}
```

### SSL/TLS Termination

```hcl
resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.main.arn
  port              = "443"
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS-1-2-2017-01"
  certificate_arn   = aws_acm_certificate.main.arn
  # ... configuration
}
```

## Next Steps

1. Implement auto-scaling
2. Set up SSL/TLS
3. Configure RDS database
4. Implement CI/CD pipeline
5. Set up disaster recovery
