# Makefile for AWS Web App Deployment

.PHONY: help init plan apply destroy validate format clean health

# Default target
help:
	@echo "AWS Web App Deployment - Available Commands"
	@echo "============================================"
	@echo "  make init          - Initialize Terraform"
	@echo "  make plan          - Plan infrastructure changes"
	@echo "  make apply         - Apply infrastructure changes"
	@echo "  make destroy       - Destroy all infrastructure"
	@echo "  make validate      - Validate Terraform configuration"
	@echo "  make format        - Format Terraform files"
	@echo "  make health        - Check application health"
	@echo "  make logs          - Stream application logs"
	@echo "  make outputs       - Show Terraform outputs"
	@echo "  make clean         - Clean temporary files"
	@echo "  make state-list    - List resources in state"

# Initialize Terraform
init:
	@echo "Initializing Terraform..."
	cd terraform && terraform init -upgrade

# Validate configuration
validate:
	@echo "Validating Terraform configuration..."
	cd terraform && terraform validate

# Format Terraform files
format:
	@echo "Formatting Terraform files..."
	cd terraform && terraform fmt -recursive

# Plan changes
plan: validate
	@echo "Planning infrastructure changes..."
	cd terraform && terraform plan -out=tfplan

# Apply changes
apply: validate
	@echo "Applying infrastructure changes..."
	cd terraform && terraform apply -auto-approve tfplan

# Destroy infrastructure
destroy: validate
	@echo "Destroying infrastructure..."
	cd terraform && terraform destroy -auto-approve

# Show outputs
outputs:
	@cd terraform && terraform output

# List state resources
state-list:
	@cd terraform && terraform state list

# Health check
health:
	@echo "Running health check..."
	@bash scripts/health_check.sh

# View logs
logs:
	@echo "Streaming application logs..."
	@ALB_DNS=$$(cd terraform && terraform output -raw alb_dns_name); \
	echo "Application URL: http://$$ALB_DNS"; \
	aws logs tail /aws/ec2/web-app/app --follow

# Clean temporary files
clean:
	@echo "Cleaning temporary files..."
	rm -rf terraform/.terraform
	rm -f terraform/tfplan
	rm -f terraform/terraform.tfstate
	rm -f terraform/.terraform.lock.hcl
	rm -rf tmp/
	@echo "Clean complete"

# Deploy new environment
deploy: init plan apply outputs

# Check before deployment
pre-deploy: validate format
	@echo "Pre-deployment checks passed"

# Full cleanup
reset: destroy clean
	@echo "Full reset complete"

# Quick status
status: outputs health

.SILENT: help validate format outputs state-list
