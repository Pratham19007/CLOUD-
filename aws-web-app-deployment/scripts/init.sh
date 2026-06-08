#!/bin/bash

# Convert scripts to executable on Windows
# This script helps set proper permissions on Linux/Mac

chmod +x scripts/*.sh
chmod +x terraform/user_data.sh

echo "✓ Scripts are now executable"
echo ""
echo "Available scripts:"
echo "  • scripts/setup.sh           - Interactive setup and deployment"
echo "  • scripts/deploy.sh          - Deploy infrastructure"
echo "  • scripts/cleanup.sh         - Destroy infrastructure"
echo "  • scripts/health_check.sh    - Check application health"
echo "  • scripts/ssh_instance.sh    - SSH into instance"
echo ""
echo "Or use Makefile commands:"
echo "  make help           - Show all commands"
echo "  make deploy         - Deploy infrastructure"
echo "  make health         - Check health"
echo "  make destroy        - Cleanup"
