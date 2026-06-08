# AWS Web Application Deployment

Complete Infrastructure-as-Code deployment of a production-ready web application on AWS using Terraform.

## Overview

This project demonstrates a secure, scalable web application deployment on AWS with:

- **VPC Networking**: Public and private subnets across multiple availability zones
- **Compute**: EC2 instances in private subnets with auto-recovery
- **Load Balancing**: Application Load Balancer for traffic distribution
- **Storage**: S3 bucket with encryption, versioning, and access controls
- **Security**: IAM roles, security groups, and principle of least privilege
- **Monitoring**: CloudWatch logs, metrics, and alarms
- **Automation**: Deployment scripts and health checks

## Architecture

```
Internet
    ↓
ALB (Public Subnets)
    ↓
Security Groups
    ↓
EC2 Instances (Private Subnets)
    ├── Node.js Web Server
    ├── IAM Role (S3 + CloudWatch access)
    └── CloudWatch Agent
    
S3 Bucket (Encrypted)
    └── Application Data Storage
```

## Prerequisites

- AWS Account with appropriate permissions
- AWS CLI configured with credentials
- Terraform >= 1.0
- Git

## Quick Start

### 1. Configure AWS Credentials

```bash
aws configure
# Enter your AWS Access Key ID
# Enter your AWS Secret Access Key
# Enter your default region (e.g., us-east-1)
```

### 2. Set Environment Variables

```bash
export AWS_REGION=us-east-1
export PROJECT_NAME=web-app
export ENVIRONMENT=production
```

### 3. Deploy Infrastructure

```bash
cd scripts
chmod +x deploy.sh
./deploy.sh
```

The deployment script will:
- Create S3 bucket for Terraform state
- Create DynamoDB table for state locking
- Initialize Terraform
- Plan and apply infrastructure changes

### 4. Access the Application

After deployment, get the ALB DNS name:

```bash
cd terraform
terraform output alb_dns_name
```

Visit `http://<alb-dns-name>` in your browser.

## Project Structure

```
aws-web-app-deployment/
├── terraform/              # Infrastructure-as-Code
│   ├── main.tf            # Provider and backend config
│   ├── variables.tf       # Input variables
│   ├── vpc.tf             # VPC, subnets, NAT
│   ├── security_groups.tf # Security groups
│   ├── ec2.tf             # EC2 instances and IAM
│   ├── alb.tf             # Application Load Balancer
│   ├── s3.tf              # S3 bucket
│   ├── cloudwatch.tf      # Monitoring
│   ├── outputs.tf         # Output values
│   └── user_data.sh       # EC2 initialization script
├── scripts/               # Deployment and management scripts
│   ├── deploy.sh          # Deploy infrastructure
│   ├── cleanup.sh         # Destroy infrastructure
│   ├── health_check.sh    # Check application health
│   └── ssh_instance.sh    # SSH into instances
├── app/                   # Node.js application
│   ├── server.js          # Express server
│   ├── package.json       # Dependencies
│   └── .env.example       # Environment variables
├── monitoring/            # Monitoring configurations
│   ├── cloudwatch-dashboard.json
│   └── alarms-config.json
└── docs/                  # Documentation
```

## Configuration

### Terraform Variables

Edit `terraform/terraform.tfvars` to customize:

```hcl
aws_region            = "us-east-1"
project_name          = "web-app"
environment           = "production"
vpc_cidr              = "10.0.0.0/16"
instance_type         = "t3.medium"
instance_count        = 2
enable_enhanced_monitoring = true
```

### Application Environment

Edit `app/.env` to configure:

```bash
NODE_ENV=production
PORT=80
AWS_REGION=us-east-1
S3_BUCKET=web-app-storage
LOG_LEVEL=info
```

## Deployment Workflow

### Plan Before Deployment

```bash
cd terraform
terraform plan
```

### Apply Changes

```bash
terraform apply
```

### View Outputs

```bash
terraform output
```

## Monitoring

### CloudWatch Dashboard

Access CloudWatch dashboard in AWS Console:
- Application metrics
- System metrics
- Request counts
- Response times
- Error rates

### CloudWatch Logs

Application logs are stored in:
- `/aws/ec2/web-app/app` - Application logs
- `/aws/ec2/web-app/system` - System logs

View logs:

```bash
aws logs tail /aws/ec2/web-app/app --follow
```

### Health Checks

```bash
cd scripts
chmod +x health_check.sh
./health_check.sh
```

## API Endpoints

### Health Check

```bash
curl http://<alb-dns-name>/health
```

Response:
```json
{
  "status": "healthy",
  "uptime": 3600,
  "timestamp": "2024-01-15T10:30:00Z",
  "instance": "ip-10-0-10-5"
}
```

### Application Status

```bash
curl http://<alb-dns-name>/api/status
```

### S3 Operations

List objects:
```bash
curl http://<alb-dns-name>/api/s3/objects
```

Upload file:
```bash
curl -X POST http://<alb-dns-name>/api/s3/upload \
  -H "Content-Type: application/json" \
  -d '{"filename":"test.txt","content":"Hello World"}'
```

## Security Best Practices

✓ EC2 instances in private subnets
✓ NAT Gateways for secure outbound traffic
✓ Security groups with restrictive rules
✓ IAM roles with least privilege
✓ S3 encryption at rest
✓ S3 versioning enabled
✓ S3 public access blocked
✓ VPC Flow Logs enabled (optional)
✓ CloudWatch monitoring
✓ Regular backups

## Cost Optimization

- Use Reserved Instances for production
- Configure auto-scaling for variable loads
- Set up AWS Budgets and alerts
- Review and remove unused resources
- Use S3 lifecycle policies for old objects

## Troubleshooting

### Instances not healthy

```bash
# Check instance status
aws ec2 describe-instances --instance-ids <instance-id>

# Check ALB target health
aws elbv2 describe-target-health --target-group-arn <tg-arn>
```

### Application logs

```bash
# SSH into instance using Systems Manager
aws ssm start-session --target <instance-id>

# View application logs
tail -f /var/log/app.log
```

### Terraform state issues

```bash
# Refresh state
terraform refresh

# Force unlock (if needed)
terraform force-unlock <lock-id>
```

## Cleanup

To remove all resources:

```bash
cd scripts
chmod +x cleanup.sh
./cleanup.sh
```

This will:
- Destroy all EC2 instances
- Remove load balancer
- Delete security groups
- Remove S3 bucket contents (manual confirmation)
- Remove VPC and networking

## Best Practices

1. **Always plan before apply**: `terraform plan`
2. **Use version control**: Commit Terraform files to Git
3. **Protect state files**: Store state in encrypted S3 with versioning
4. **Enable logging**: CloudWatch logs for debugging
5. **Monitor costs**: Set up AWS Budgets
6. **Regular updates**: Keep AMIs and packages updated
7. **Backup data**: S3 versioning and cross-region replication
8. **Security**: Regular security group audits

## Support

For issues or questions:
1. Check CloudWatch logs
2. Review Terraform state
3. Check AWS console for resource status
4. Run health check script

## License

MIT

## References

- [AWS VPC Documentation](https://docs.aws.amazon.com/vpc/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS Security Best Practices](https://aws.amazon.com/architecture/security-identity-compliance/)
- [AWS Well-Architected Framework](https://aws.amazon.com/architecture/well-architected/)
