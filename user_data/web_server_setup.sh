#!/bin/bash

# Update system packages
yum update -y || true

# Install Apache web server
yum install -y httpd

# Enable and start Apache
systemctl enable httpd
systemctl start httpd

# Get instance metadata (with retry)
for i in 1 2 3; do
  TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 21600" 2>/dev/null) && break
  sleep 5
done
INSTANCE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-id 2>/dev/null || echo "unknown")
AVAILABILITY_ZONE=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/placement/availability-zone 2>/dev/null || echo "unknown")
PRIVATE_IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/local-ipv4 2>/dev/null || echo "unknown")

# Create a simple HTML page showing instance information
cat <<EOF > /var/www/html/index.html
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>TechCorp Web Server</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            margin: 0;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        }
        .container {
            background: white;
            padding: 40px;
            border-radius: 10px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.3);
            text-align: center;
        }
        h1 {
            color: #333;
            margin-bottom: 20px;
        }
        .info {
            background: #f5f5f5;
            padding: 20px;
            border-radius: 5px;
            margin-top: 20px;
        }
        .info p {
            margin: 10px 0;
            color: #666;
        }
        .label {
            font-weight: bold;
            color: #333;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>Welcome to TechCorp!</h1>
        <p>This page is served by an Apache web server running on AWS EC2.</p>
        <div class="info">
            <p><span class="label">Instance ID:</span> $INSTANCE_ID</p>
            <p><span class="label">Availability Zone:</span> $AVAILABILITY_ZONE</p>
            <p><span class="label">Private IP:</span> $PRIVATE_IP</p>
        </div>
    </div>
</body>
</html>
EOF

# Enable password authentication for SSH
sed -i 's/^PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config
sed -i 's/^#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config

# Set password for ec2-user (will be replaced by Terraform template)
echo "ec2-user:${SSH_PASSWORD}" | chpasswd

# Restart SSH service to apply changes
systemctl restart sshd

echo "Web server setup completed successfully!"
