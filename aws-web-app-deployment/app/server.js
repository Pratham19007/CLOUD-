const express = require('express');
const AWS = require('aws-sdk');
const os = require('os');
require('dotenv').config();

const app = express();
const port = process.env.PORT || 3000;

// Configure AWS (disable EC2 metadata locally to avoid startup hangs)
if (process.env.AWS_EC2_METADATA_DISABLED !== 'false') {
  process.env.AWS_EC2_METADATA_DISABLED = 'true';
}
AWS.config.update({ region: process.env.AWS_REGION || 'us-east-1' });

let s3;
function getS3() {
  if (!s3) s3 = new AWS.S3();
  return s3;
}

// Middleware
app.use(express.json());
app.use(express.static('public'));

// Health check endpoint
app.get('/health', (req, res) => {
  res.status(200).json({
    status: 'healthy',
    uptime: process.uptime(),
    timestamp: new Date().toISOString(),
    instance: os.hostname()
  });
});

// Status endpoint
app.get('/api/status', (req, res) => {
  res.json({
    service: 'AWS Web Application',
    version: '1.0.0',
    environment: process.env.NODE_ENV || 'production',
    uptime: process.uptime(),
    hostname: os.hostname(),
    platform: os.platform(),
    memory: {
      total: os.totalmem(),
      free: os.freemem(),
      used: os.totalmem() - os.freemem()
    },
    cpus: os.cpus().length
  });
});

// S3 endpoint - list objects
app.get('/api/s3/objects', async (req, res) => {
  try {
    const bucket = process.env.S3_BUCKET;
    if (!bucket) {
      return res.status(400).json({ error: 'S3_BUCKET environment variable not set' });
    }

    const params = {
      Bucket: bucket,
      MaxKeys: 10
    };

    const data = await getS3().listObjects(params).promise();
    res.json({
      bucket,
      objects: data.Contents || [],
      count: (data.Contents || []).length
    });
  } catch (err) {
    console.error('S3 Error:', err);
    res.status(500).json({ error: err.message });
  }
});

// Upload to S3
app.post('/api/s3/upload', async (req, res) => {
  try {
    const { filename, content } = req.body;
    
    if (!filename || !content) {
      return res.status(400).json({ error: 'filename and content required' });
    }

    const bucket = process.env.S3_BUCKET;
    const params = {
      Bucket: bucket,
      Key: filename,
      Body: content,
      ContentType: 'text/plain'
    };

    await getS3().putObject(params).promise();
    
    res.json({
      message: 'File uploaded successfully',
      bucket,
      key: filename
    });
  } catch (err) {
    console.error('Upload Error:', err);
    res.status(500).json({ error: err.message });
  }
});

// Root endpoint
app.get('/', (req, res) => {
  res.send(`
    <!DOCTYPE html>
    <html>
    <head>
        <title>AWS Web Application</title>
        <style>
            * { margin: 0; padding: 0; box-sizing: border-box; }
            body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); min-height: 100vh; display: flex; align-items: center; }
            .container { max-width: 900px; width: 100%; margin: 0 auto; padding: 20px; }
            .card { background: white; border-radius: 10px; box-shadow: 0 10px 40px rgba(0,0,0,0.2); padding: 40px; margin-bottom: 20px; }
            h1 { color: #333; margin-bottom: 20px; }
            h2 { color: #667eea; font-size: 1.3em; margin-top: 30px; margin-bottom: 15px; border-bottom: 2px solid #667eea; padding-bottom: 10px; }
            .status-badge { display: inline-block; background: #4caf50; color: white; padding: 8px 16px; border-radius: 20px; margin-bottom: 20px; }
            .info-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 20px; margin-bottom: 20px; }
            .info-item { background: #f5f5f5; padding: 15px; border-radius: 5px; border-left: 4px solid #667eea; }
            .info-label { color: #666; font-size: 0.9em; font-weight: 600; text-transform: uppercase; }
            .info-value { color: #333; font-size: 1.1em; margin-top: 5px; }
            .code { background: #1e1e1e; color: #d4d4d4; padding: 15px; border-radius: 5px; overflow-x: auto; font-family: 'Courier New', monospace; font-size: 0.9em; }
            .btn { display: inline-block; background: #667eea; color: white; padding: 10px 20px; border-radius: 5px; text-decoration: none; margin-right: 10px; margin-top: 10px; cursor: pointer; border: none; }
            .btn:hover { background: #764ba2; }
            .endpoint-list { list-style: none; }
            .endpoint-list li { background: #f5f5f5; padding: 12px; margin-bottom: 10px; border-radius: 5px; border-left: 4px solid #667eea; font-family: 'Courier New', monospace; }
            .endpoint-method { color: #667eea; font-weight: 600; }
        </style>
    </head>
    <body>
        <div class="container">
            <div class="card">
                <div class="status-badge">✓ Running</div>
                <h1>AWS Web Application</h1>
                <p>A production-ready web application deployed on AWS with:</p>
                
                <h2>Infrastructure</h2>
                <div class="info-grid">
                    <div class="info-item">
                        <div class="info-label">Computing</div>
                        <div class="info-value">EC2 in Private Subnets</div>
                    </div>
                    <div class="info-item">
                        <div class="info-label">Load Balancing</div>
                        <div class="info-value">Application Load Balancer</div>
                    </div>
                    <div class="info-item">
                        <div class="info-label">Storage</div>
                        <div class="info-value">S3 with Versioning & Encryption</div>
                    </div>
                    <div class="info-item">
                        <div class="info-label">Monitoring</div>
                        <div class="info-value">CloudWatch Metrics & Logs</div>
                    </div>
                    <div class="info-item">
                        <div class="info-label">Security</div>
                        <div class="info-value">IAM Roles & Security Groups</div>
                    </div>
                    <div class="info-item">
                        <div class="info-label">Network</div>
                        <div class="info-value">VPC with NAT Gateways</div>
                    </div>
                </div>

                <h2>Available Endpoints</h2>
                <ul class="endpoint-list">
                    <li><span class="endpoint-method">GET</span> /health - Health check</li>
                    <li><span class="endpoint-method">GET</span> /api/status - Application status</li>
                    <li><span class="endpoint-method">GET</span> /api/s3/objects - List S3 objects</li>
                    <li><span class="endpoint-method">POST</span> /api/s3/upload - Upload to S3</li>
                </ul>

                <h2>Deployment Details</h2>
                <div class="code">
Hostname: ${os.hostname()}
Platform: ${os.platform()}
Node Version: ${process.version}
Memory: ${Math.round(os.totalmem() / 1024 / 1024 / 1024)} GB
CPUs: ${os.cpus().length}
Uptime: ${Math.floor(process.uptime())} seconds
                </div>

                <h2>Terraform Configuration</h2>
                <p>This application was deployed using Infrastructure-as-Code with Terraform. Key resources:</p>
                <ul style="margin-left: 20px; margin-top: 10px;">
                    <li>VPC with public and private subnets across multiple AZs</li>
                    <li>NAT Gateways for secure outbound traffic</li>
                    <li>Auto-scaling EC2 instances in private subnets</li>
                    <li>Application Load Balancer with health checks</li>
                    <li>S3 bucket with encryption and versioning</li>
                    <li>IAM roles with principle of least privilege</li>
                    <li>CloudWatch monitoring and alarms</li>
                    <li>Security Groups with restrictive ingress rules</li>
                </ul>

                <h2>Next Steps</h2>
                <button class="btn" onclick="testEndpoint('/health')">Test Health Check</button>
                <button class="btn" onclick="testEndpoint('/api/status')">Get Status</button>
                <button class="btn" onclick="testEndpoint('/api/s3/objects')">List S3 Objects</button>

            </div>
        </div>

        <script>
            function testEndpoint(endpoint) {
                fetch(endpoint)
                    .then(response => response.json())
                    .then(data => {
                        alert('Response:\\n' + JSON.stringify(data, null, 2));
                    })
                    .catch(error => alert('Error: ' + error));
            }
        </script>
    </body>
    </html>
  `);
});

// Error handling
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({
    error: 'Internal Server Error',
    message: process.env.NODE_ENV === 'production' ? 'An error occurred' : err.message
  });
});

// Start server
app.listen(port, '0.0.0.0', () => {
  console.log(`Server running at http://0.0.0.0:${port}/`);
  console.log(`Health check: http://0.0.0.0:${port}/health`);
});
