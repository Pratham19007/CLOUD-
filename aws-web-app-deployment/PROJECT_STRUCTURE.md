# Project Structure

```
aws-web-app-deployment/
│
├── 📁 terraform/                    # Infrastructure-as-Code
│   ├── main.tf                      # Provider configuration
│   ├── variables.tf                 # Input variables
│   ├── vpc.tf                       # VPC, subnets, NAT
│   ├── security_groups.tf           # Security groups
│   ├── ec2.tf                       # EC2 instances, IAM
│   ├── alb.tf                       # Application Load Balancer
│   ├── s3.tf                        # S3 bucket
│   ├── cloudwatch.tf                # Monitoring setup
│   ├── outputs.tf                   # Output values
│   ├── user_data.sh                 # EC2 initialization script
│   ├── terraform.tfvars.example     # Example variables
│   └── .terraform/                  # (Generated) Terraform modules
│
├── 📁 scripts/                      # Automation scripts
│   ├── setup.sh                     # Interactive setup
│   ├── deploy.sh                    # Deploy infrastructure
│   ├── cleanup.sh                   # Destroy infrastructure
│   ├── health_check.sh              # Health monitoring
│   ├── ssh_instance.sh              # SSH access
│   └── init.sh                      # Initialize scripts
│
├── 📁 app/                          # Node.js web application
│   ├── server.js                    # Express server
│   ├── package.json                 # Dependencies
│   └── .env.example                 # Environment variables
│
├── 📁 docs/                         # Documentation
│   ├── README.md                    # Main documentation
│   ├── DEPLOYMENT_GUIDE.md          # Step-by-step guide
│   └── TERRAFORM_GUIDE.md           # Terraform reference
│
├── 📁 monitoring/                   # Monitoring configuration
│   └── cloudwatch-config.json       # CloudWatch setup
│
├── 📄 README.md                     # Getting started
├── 📄 QUICK_REFERENCE.md            # Quick commands
├── 📄 Makefile                      # Make commands
├── 📄 .gitignore                    # Git ignore rules
└── 📄 .env.example                  # Environment template
```

## File Descriptions

### Terraform Files

| File | Purpose |
|------|---------|
| main.tf | AWS provider and backend (S3 state) configuration |
| variables.tf | All input variables with defaults |
| vpc.tf | VPC, public/private subnets, NAT gateways |
| security_groups.tf | ALB and EC2 security groups |
| ec2.tf | EC2 instances, IAM roles, instance profiles |
| alb.tf | Application Load Balancer, target groups, listeners |
| s3.tf | S3 bucket with encryption, versioning, policies |
| cloudwatch.tf | Log groups, metrics, alarms, dashboards |
| outputs.tf | Output values for CLI display |
| user_data.sh | Script for EC2 initialization (Node.js, CloudWatch) |

### Scripts

| Script | Purpose |
|--------|---------|
| setup.sh | Interactive guided setup and deployment |
| deploy.sh | Automated deployment with S3 backend setup |
| cleanup.sh | Remove all resources with confirmation |
| health_check.sh | Monitor application and infrastructure health |
| ssh_instance.sh | Connect to EC2 instances via Systems Manager |
| init.sh | Set script permissions on Unix systems |

### Application Files

| File | Purpose |
|------|---------|
| server.js | Express.js web server with API endpoints |
| package.json | Node.js dependencies and scripts |
| .env.example | Environment variables template |

### Documentation

| File | Purpose |
|------|---------|
| README.md | Quick start and overview |
| DEPLOYMENT_GUIDE.md | Step-by-step deployment instructions |
| TERRAFORM_GUIDE.md | Terraform concepts and patterns |
| QUICK_REFERENCE.md | Common commands and troubleshooting |

### Configuration

| File | Purpose |
|------|---------|
| Makefile | Make targets for common operations |
| .gitignore | Git ignore patterns |
| .env.example | Environment template for application |
| cloudwatch-config.json | CloudWatch dashboards and alarms |

## Key Resources Created

### Network
- VPC (10.0.0.0/16)
- 2 Public subnets
- 2 Private subnets
- NAT Gateways
- Internet Gateway
- Route tables

### Compute
- 2 EC2 t3.medium instances (default)
- IAM role with S3 and CloudWatch permissions
- Security groups
- Auto-recovery enabled

### Load Balancing
- Application Load Balancer
- Target group with health checks
- HTTP/HTTPS listeners

### Storage
- S3 bucket with encryption
- Versioning enabled
- Public access blocked

### Monitoring
- CloudWatch log groups
- Performance metrics
- Alarms and dashboards
- Application and system logs

## Total Configuration

- **Infrastructure Code**: ~600 lines of Terraform HCL
- **Application Code**: ~300 lines of Node.js
- **Documentation**: ~2000 lines
- **Scripts**: ~400 lines of bash
- **Configuration Files**: ~500 lines

## Next Steps After Deployment

1. ✅ Deploy infrastructure (Done by this project)
2. ⭕ Configure custom domain
3. ⭕ Enable SSL/TLS certificate
4. ⭕ Set up auto-scaling
5. ⭕ Add database (RDS)
6. ⭕ Implement CI/CD pipeline
7. ⭕ Configure backup strategy
8. ⭕ Add CloudFront CDN
9. ⭕ Enable VPC Flow Logs
10. ⭕ Set up multi-region failover
