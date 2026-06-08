# AWS Web App - Getting Started

## 1. Quick Start (5 minutes)

```bash
# Navigate to project
cd aws-web-app-deployment

# Set AWS credentials
export AWS_ACCESS_KEY_ID=your_key
export AWS_SECRET_ACCESS_KEY=your_secret
export AWS_REGION=us-east-1

# Deploy
cd terraform
terraform init
terraform apply -var="instance_count=2"

# Get URL
terraform output alb_dns_name
```

## 2. What Gets Deployed

### Network
- VPC (10.0.0.0/16)
- 2 Public subnets (10.0.1.0/24, 10.0.2.0/24)
- 2 Private subnets (10.0.10.0/24, 10.0.11.0/24)
- NAT Gateways for outbound traffic
- Internet Gateway for public access

### Compute
- 2 EC2 t3.medium instances
- Auto-recovery enabled
- IAM role with S3 + CloudWatch permissions
- Node.js web server

### Load Balancing
- Application Load Balancer
- Target group with health checks
- HTTP listener on port 80

### Storage
- S3 bucket with encryption
- Versioning enabled
- Public access blocked

### Monitoring
- CloudWatch log groups
- Performance metrics
- CloudWatch alarms
- Dashboard

## 3. Access the Application

```bash
# Get the DNS name
ALB_DNS=$(terraform output -raw alb_dns_name)

# Test health endpoint
curl http://$ALB_DNS/health

# Visit in browser
open http://$ALB_DNS

# Check status
curl http://$ALB_DNS/api/status
```

## 4. Common Operations

### Scale Up
```bash
terraform apply -var="instance_count=4"
```

### View Metrics
```bash
aws cloudwatch get-metric-statistics \
  --namespace AWS/ApplicationELB \
  --metric-name TargetResponseTime \
  --start-time 2024-01-01T00:00:00Z \
  --end-time 2024-01-02T00:00:00Z \
  --period 300 \
  --statistics Average
```

### SSH into Instance
```bash
# Using Systems Manager Session Manager
aws ssm start-session --target <instance-id>

# Or using EC2 Instance Connect
aws ec2-instance-connect open-tunnel --instance-id <instance-id>
```

### View Logs
```bash
# Application logs
aws logs tail /aws/ec2/web-app/app --follow

# System logs
aws logs tail /aws/ec2/web-app/system --follow
```

## 5. Cleanup

```bash
terraform destroy -auto-approve

# Or use cleanup script
cd ../scripts
./cleanup.sh
```

## 6. Estimate Costs

**Typical monthly cost for 2 instances:**
- EC2 t3.medium (2x): $30
- ALB: $15
- Data transfer: $0-10
- S3 storage: $0-5
- **Total: ~$45-60/month**

## 7. Next Steps

- [ ] Set up custom domain
- [ ] Enable SSL/TLS
- [ ] Configure auto-scaling
- [ ] Set up RDS database
- [ ] Implement CI/CD
- [ ] Add VPC Flow Logs
- [ ] Configure backup strategy

## Support

- Check CloudWatch logs for errors
- Review Terraform state: `terraform state list`
- View AWS resources: AWS Console
- Run health check: `../scripts/health_check.sh`
