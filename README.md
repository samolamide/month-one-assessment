# TechCorp AWS Infrastructure - Terraform Assessment

This Terraform configuration provisions a complete AWS infrastructure for TechCorp's web application, including high availability, secure network isolation, and scalable architecture.

## Architecture Overview

```
                                    ┌─────────────────────────────────────────────────────────────┐
                                    │                         VPC (10.0.0.0/16)                   │
                                    │                                                             │
    ┌───────────┐                   │  ┌─────────────────────┐    ┌─────────────────────┐        │
    │  Internet │◄──────────────────┼──│   Public Subnet 1   │    │   Public Subnet 2   │        │
    └───────────┘                   │  │    (10.0.1.0/24)    │    │    (10.0.2.0/24)    │        │
          │                         │  │                     │    │                     │        │
          │                         │  │  ┌─────────────┐    │    │  ┌─────────────┐    │        │
          │                         │  │  │   Bastion   │    │    │  │  NAT GW 2   │    │        │
          │                         │  │  │    Host     │    │    │  └─────────────┘    │        │
          │                         │  │  └─────────────┘    │    │                     │        │
          │                         │  │  ┌─────────────┐    │    │                     │        │
          │                         │  │  │  NAT GW 1   │    │    │                     │        │
          │                         │  │  └─────────────┘    │    │                     │        │
          │                         │  └─────────────────────┘    └─────────────────────┘        │
          │                         │              │                        │                    │
          │                         │  ┌───────────┴────────────────────────┴───────────┐        │
          │                         │  │           Application Load Balancer            │        │
          │                         │  └───────────┬────────────────────────┬───────────┘        │
          │                         │              │                        │                    │
          │                         │  ┌───────────▼───────────┐ ┌──────────▼───────────┐        │
          │                         │  │   Private Subnet 1    │ │   Private Subnet 2   │        │
          │                         │  │    (10.0.3.0/24)      │ │    (10.0.4.0/24)     │        │
          │                         │  │                       │ │                      │        │
          │                         │  │  ┌─────────────────┐  │ │  ┌────────────────┐  │        │
          │                         │  │  │  Web Server 1   │  │ │  │  Web Server 2  │  │        │
          │                         │  │  │   (Apache)      │  │ │  │   (Apache)     │  │        │
          │                         │  │  └─────────────────┘  │ │  └────────────────┘  │        │
          │                         │  │                       │ │                      │        │
          │                         │  │  ┌─────────────────┐  │ │                      │        │
          │                         │  │  │   DB Server     │  │ │                      │        │
          │                         │  │  │  (PostgreSQL)   │  │ │                      │        │
          │                         │  │  └─────────────────┘  │ │                      │        │
          │                         │  └───────────────────────┘ └──────────────────────┘        │
          │                         │                                                             │
                                    └─────────────────────────────────────────────────────────────┘
```

## Infrastructure Components

| Component | Description |
|-----------|-------------|
| **VPC** | 10.0.0.0/16 with DNS hostnames and support enabled |
| **Public Subnets** | 2 subnets (10.0.1.0/24, 10.0.2.0/24) across 2 AZs |
| **Private Subnets** | 2 subnets (10.0.3.0/24, 10.0.4.0/24) across 2 AZs |
| **Internet Gateway** | For public subnet internet access |
| **NAT Gateways** | 2 NAT gateways for private subnet internet access |
| **Bastion Host** | t3.micro in public subnet with Elastic IP |
| **Web Servers** | 2x t3.micro with Apache in private subnets |
| **Database Server** | t3.small with PostgreSQL in private subnet |
| **Application Load Balancer** | Distributes traffic to web servers |

## Prerequisites

1. **AWS Account** with appropriate permissions
2. **AWS CLI** installed and configured
3. **Terraform** >= 1.0 installed
4. **SSH Key Pair** created in AWS (or create one during deployment)
5. **Your Public IP Address** for bastion SSH access

## Deployment Steps

### 1. Clone the Repository

```bash
git clone https://github.com/YOUR_USERNAME/month-one-assessment.git
cd month-one-assessment/terraform-assessment
```

### 2. Create terraform.tfvars

Copy the example file and update with your values:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with your specific values:

```hcl
aws_region        = "us-east-1"
key_pair_name     = "your-existing-key-pair"
my_ip_address     = "YOUR_PUBLIC_IP/32"
ssh_password      = "YourSecurePassword123!"
db_password       = "YourSecureDBPassword123!"
```

> **Note:** Find your public IP at [whatismyipaddress.com](https://whatismyipaddress.com/)

### 3. Initialize Terraform

```bash
terraform init
```

### 4. Review the Plan

```bash
terraform plan
```

Review the output to ensure all resources will be created as expected.

### 5. Apply the Configuration

```bash
terraform apply
```

Type `yes` when prompted to confirm.

### 6. Note the Outputs

After successful deployment, note the following outputs:
- `vpc_id` - VPC identifier
- `load_balancer_dns_name` - URL to access the web application
- `bastion_public_ip` - IP for SSH access

## Accessing the Infrastructure

### Access Web Application

Open the Load Balancer DNS name in your browser:

```
http://<load_balancer_dns_name>
```

### SSH to Bastion Host

```bash
ssh -i your-key.pem ec2-user@<bastion_public_ip>
```

### SSH to Web/DB Servers (from Bastion)

From the bastion host, SSH to private instances using password authentication:

```bash
# SSH to Web Server 1
ssh ec2-user@<web_server_1_private_ip>

# SSH to Web Server 2
ssh ec2-user@<web_server_2_private_ip>

# SSH to Database Server
ssh ec2-user@<db_server_private_ip>
```

Enter the SSH password when prompted.

### Connect to PostgreSQL (from DB Server)

```bash
# From the database server
psql -U postgres -d techcorp_db
# Enter the db_password when prompted

# Or connect as application user
psql -U techcorp_user -d techcorp_db
```

## Security Groups

| Security Group | Inbound Rules |
|----------------|---------------|
| **Bastion SG** | SSH (22) from your IP only |
| **Web SG** | HTTP (80), HTTPS (443) from anywhere; SSH (22) from Bastion SG |
| **Database SG** | PostgreSQL (5432) from Web SG; SSH (22) from Bastion SG |
| **ALB SG** | HTTP (80), HTTPS (443) from anywhere |

## Cleanup Instructions

To destroy all created resources:

```bash
terraform destroy
```

Type `yes` when prompted to confirm.

> **Warning:** This will permanently delete all resources. Ensure you have backed up any important data.

## File Structure

```
terraform-assessment/
├── main.tf                 # All resource definitions
├── variables.tf            # Variable declarations
├── outputs.tf              # Output definitions
├── terraform.tfvars.example # Example variable values
├── user_data/
│   ├── web_server_setup.sh # Apache installation script
│   └── db_server_setup.sh  # PostgreSQL installation script
└── README.md               # This file
```

## Troubleshooting

### Cannot SSH to Bastion
- Verify your IP address in `my_ip_address` variable
- Check that the key pair exists in AWS
- Ensure security group rules are correct

### Web Servers Not Healthy
- Wait 2-3 minutes for user data scripts to complete
- Check instance system logs in AWS Console
- Verify security group allows traffic from ALB

### Cannot Connect to Database
- Ensure you're connecting from a web server
- Verify PostgreSQL is running: `sudo systemctl status postgresql`
- Check pg_hba.conf configuration

## Cost Considerations

This infrastructure includes:
- 4 EC2 instances (1 bastion, 2 web, 1 db)
- 2 NAT Gateways (charged hourly + data transfer)
- 1 Application Load Balancer
- 3 Elastic IPs

**Estimated monthly cost:** ~$150-200 USD (varies by region and usage)

> **Tip:** Remember to run `terraform destroy` when not in use to avoid unnecessary charges.

## Author

Created for AltSchool Cloud Engineering - Third Semester Assessment
