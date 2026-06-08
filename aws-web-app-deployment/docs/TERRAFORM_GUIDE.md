# Terraform Configuration Guide

## Backend Configuration

The Terraform backend is configured to use S3 with DynamoDB state locking:

```hcl
backend "s3" {
  bucket         = "terraform-state-bucket"
  key            = "web-app/terraform.tfstate"
  region         = "us-east-1"
  encrypt        = true
  dynamodb_table = "terraform-lock"
}
```

### Requirements

- S3 bucket with versioning enabled
- DynamoDB table for state locking
- Encrypted state at rest

## State Management

### View Current State

```bash
terraform show
```

### List Resources in State

```bash
terraform state list
```

### Show Specific Resource

```bash
terraform state show aws_instance.app[0]
```

### Import External Resource

```bash
terraform import aws_instance.app[0] i-1234567890abcdef0
```

### Remove Resource from State

```bash
terraform state rm aws_instance.app[0]
```

## Variables and Outputs

### Input Variables

Location: `variables.tf`

- `aws_region` - AWS region (default: us-east-1)
- `project_name` - Project identifier
- `environment` - Deployment environment
- `vpc_cidr` - VPC CIDR block
- `instance_type` - EC2 instance type
- `instance_count` - Number of instances

### Output Values

Get outputs after deployment:

```bash
terraform output              # All outputs
terraform output -json        # JSON format
terraform output alb_dns_name # Specific output
```

Key outputs:
- `vpc_id` - VPC identifier
- `alb_dns_name` - Application Load Balancer DNS
- `s3_bucket_name` - S3 bucket for storage
- `application_url` - Full application URL

## Modifying Infrastructure

### Add Resources

1. Edit module files
2. Run `terraform plan`
3. Review changes
4. Run `terraform apply`

### Remove Resources

```bash
# Remove from configuration
rm terraform/<file>.tf

# Plan and apply
terraform plan
terraform apply
```

### Replace Resources

```bash
terraform destroy -target aws_instance.app
terraform apply
```

## Tagging Strategy

All resources include default tags:

```hcl
default_tags {
  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    CreatedAt   = timestamp()
  }
}
```

Add custom tags in resource definition:

```hcl
resource "aws_instance" "app" {
  # ... configuration
  tags = {
    Name = "app-instance"
    Role = "web-server"
  }
}
```

## Drift Detection

Detect manual changes to infrastructure:

```bash
terraform plan
```

If resources have drifted, options:
1. Update Terraform configuration
2. Import manual changes
3. Refresh state: `terraform refresh`

## Provider Configuration

### Multiple Regions

```hcl
provider "aws" {
  alias  = "us-west-2"
  region = "us-west-2"
}

resource "aws_instance" "app_west" {
  provider = aws.us-west-2
}
```

### Assume Role

```hcl
provider "aws" {
  assume_role {
    role_arn = "arn:aws:iam::<account>:role/TerraformRole"
  }
}
```

## Troubleshooting

### Invalid Configuration

```bash
terraform validate
terraform fmt
```

### State Lock Issues

```bash
terraform force-unlock <lock-id>
```

### Resource Creation Timeout

Increase timeout in provider:

```hcl
provider "aws" {
  default_tags {
    tags = {}
  }

  skip_requesting_account_id = false
}
```

### Debug Logging

```bash
export TF_LOG=DEBUG
export TF_LOG_PATH=terraform.log
terraform apply
```

## Best Practices

1. **Use remote state**: Always use S3 backend
2. **Enable locking**: Prevent concurrent modifications
3. **Version control**: Commit Terraform files
4. **Code formatting**: `terraform fmt -recursive`
5. **Validate before apply**: `terraform plan`
6. **Separate environments**: Different state files per environment
7. **Sensitive data**: Use AWS Secrets Manager
8. **Documentation**: Comment complex resources

## Common Patterns

### Conditional Resources

```hcl
resource "aws_instance" "optional" {
  count = var.create_instance ? 1 : 0
  # ...
}
```

### For Each Pattern

```hcl
resource "aws_security_group_rule" "ingress" {
  for_each = toset(var.allowed_ports)
  # ...
}
```

### Module Usage

```hcl
module "vpc" {
  source = "./modules/vpc"
  cidr   = var.vpc_cidr
}
```
