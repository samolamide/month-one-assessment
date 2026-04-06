#!/bin/bash

# Update system packages
yum update -y || true

# Install PostgreSQL
amazon-linux-extras install postgresql14 -y
yum install -y postgresql-server postgresql

# Initialize PostgreSQL database
sudo postgresql-setup --initdb

# Configure PostgreSQL to allow password authentication
sed -i "s/#listen_addresses = 'localhost'/listen_addresses = '*'/" /var/lib/pgsql/data/postgresql.conf

# Configure pg_hba.conf for password authentication
cat <<EOF > /var/lib/pgsql/data/pg_hba.conf
# TYPE  DATABASE        USER            ADDRESS                 METHOD
local   all             all                                     peer
host    all             all             127.0.0.1/32            md5
host    all             all             ::1/128                 md5
host    all             all             10.0.0.0/16             md5
EOF

# Enable and start PostgreSQL
systemctl enable postgresql
systemctl start postgresql

# Set postgres user password and create application database
sudo -u postgres psql -c "ALTER USER postgres WITH PASSWORD '${DB_PASSWORD}';"
sudo -u postgres psql -c "CREATE DATABASE techcorp_db;"
sudo -u postgres psql -c "CREATE USER techcorp_user WITH ENCRYPTED PASSWORD '${DB_PASSWORD}';"
sudo -u postgres psql -c "GRANT ALL PRIVILEGES ON DATABASE techcorp_db TO techcorp_user;"

# Enable password authentication for SSH
sed -i 's/^PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config
sed -i 's/^#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config

# Set password for ec2-user (will be replaced by Terraform template)
echo "ec2-user:${SSH_PASSWORD}" | chpasswd

# Restart SSH service to apply changes
systemctl restart sshd

echo "Database server setup completed successfully!"
