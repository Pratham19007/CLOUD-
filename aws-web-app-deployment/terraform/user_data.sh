#!/bin/bash
set -e

echo "Starting EC2 user data script..."

# Update system packages
yum update -y

# Install required tools
yum install -y \
    git \
    curl \
    wget \
    htop \
    tmux \
    unzip \
    amazon-cloudwatch-agent \
    python3-pip

# Install Node.js (prefer distro package, fallback to NodeSource 16)
if ! yum install -y nodejs; then
  curl -fsSL https://rpm.nodesource.com/setup_16.x | bash -
  yum install -y nodejs
fi

# Create application directory
mkdir -p /opt/${app_name}
cd /opt/${app_name}

# Create a simple Node.js web server
cat > server.js << 'EOF'
const http = require('http');
const os = require('os');
const fs = require('fs');

const PORT = 80;
const hostname = '0.0.0.0';

const server = http.createServer((req, res) => {
  res.statusCode = 200;
  res.setHeader('Content-Type', 'text/html; charset=utf-8');
  
  let html = `
    <!DOCTYPE html>
    <html>
    <head>
        <title>AWS Web Application</title>
        <style>
            body { font-family: Arial, sans-serif; margin: 40px; }
            .container { max-width: 800px; margin: 0 auto; }
            .info { background: #f0f0f0; padding: 20px; border-radius: 5px; margin: 10px 0; }
            .status { color: green; font-weight: bold; }
        </style>
    </head>
    <body>
        <div class="container">
            <h1>✓ AWS Web Application</h1>
            <div class="info">
                <p><strong>Instance Hostname:</strong> $${os.hostname()}</p>
                <p><strong>Instance IP:</strong> $${getLocalIP()}</p>
                <p><strong>Platform:</strong> $${os.platform()}</p>
                <p><strong>Uptime:</strong> $${Math.floor(os.uptime() / 60)} minutes</p>
                <p class="status">Status: Running Successfully</p>
            </div>
            <div class="info">
                <h2>Deployment Details</h2>
                <ul>
                    <li>VPC: Secured with public/private subnets</li>
                    <li>Load Balancer: Application Load Balancer (ALB)</li>
                    <li>Storage: S3 bucket for scalable storage</li>
                    <li>Monitoring: CloudWatch with metrics and logs</li>
                    <li>Security: IAM roles and Security Groups</li>
                </ul>
            </div>
        </div>
    </body>
    </html>
  `;
  
  res.end(html);
});

function getLocalIP() {
  const interfaces = os.networkInterfaces();
  for (const name of Object.keys(interfaces)) {
    for (const iface of interfaces[name]) {
      if (iface.family === 'IPv4' && !iface.internal) {
        return iface.address;
      }
    }
  }
  return 'localhost';
}

server.listen(PORT, hostname, () => {
  console.log(`Server running at http://$${hostname}:$${PORT}/`);
});
EOF

# Start the Node.js server
nohup node server.js > /var/log/app.log 2>&1 &
echo $$! > /var/run/app.pid

# Configure CloudWatch Agent
cat > /opt/aws/amazon-cloudwatch-agent/etc/config.json << 'EOF'
{
  "logs": {
    "logs_collected": {
      "files": {
        "collect_list": [
          {
            "file_path": "/var/log/app.log",
            "log_group_name": "/aws/ec2/${app_name}/app",
            "log_stream_name": "{instance_id}"
          },
          {
            "file_path": "/var/log/messages",
            "log_group_name": "/aws/ec2/${app_name}/system",
            "log_stream_name": "{instance_id}"
          }
        ]
      }
    }
  },
  "metrics": {
    "metrics_collected": {
      "cpu": {
        "measurement": [
          {
            "name": "cpu_usage_idle",
            "rename": "CPU_USAGE_IDLE",
            "unit": "Percent"
          },
          "cpu_usage_iowait",
          {
            "name": "cpu_usage_system",
            "rename": "CPU_USAGE_SYSTEM",
            "unit": "Percent"
          }
        ],
        "metrics_collection_interval": 60,
        "resources": [
          "*"
        ]
      },
      "disk": {
        "measurement": [
          {
            "name": "used_percent",
            "rename": "DISK_USED",
            "unit": "Percent"
          }
        ],
        "metrics_collection_interval": 60,
        "resources": [
          "/"
        ]
      },
      "mem": {
        "measurement": [
          {
            "name": "mem_used_percent",
            "rename": "MEM_USED",
            "unit": "Percent"
          }
        ],
        "metrics_collection_interval": 60
      }
    }
  }
}
EOF

# Start CloudWatch Agent
/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a fetch-config \
  -m ec2 \
  -s \
  -c file:/opt/aws/amazon-cloudwatch-agent/etc/config.json

echo "EC2 setup completed successfully!"
