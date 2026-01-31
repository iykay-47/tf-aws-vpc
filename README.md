# AWS VPC Infrastructure with Terraform
hello
## 📋 Project Overview

This project demonstrates automated deployment of a production-ready AWS infrastructure using Terraform. It creates a custom VPC with public and private subnets, implements a three-tier architecture with bastion hosts, web servers, and database instances, all secured with properly configured security groups.

### Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                          AWS VPC (10.0.0.0/16)                  │
│                                                                 │
│  ┌────────────────────────────────────────────────────────┐    │
│  │                   Internet Gateway                      │    │
│  └──────────────────────┬─────────────────────────────────┘    │
│                         │                                       │
│  ┌──────────────────────┴──────────────────────────────────┐   │
│  │              Public Subnets (Multiple AZs)              │   │
│  │                                                          │   │
│  │  ┌─────────────┐    ┌─────────────┐    ┌────────────┐  │   │
│  │  │ Bastion     │    │  NAT        │    │   Web      │  │   │
│  │  │ Host + EIP  │    │  Gateway    │    │  Instance  │  │   │
│  │  └──────┬──────┘    └──────┬──────┘    └─────┬──────┘  │   │
│  └─────────┼──────────────────┼─────────────────┼─────────┘   │
│            │                  │                 │              │
│            │         ┌────────┴─────────┐       │              │
│            │         │                  │       │              │
│  ┌─────────┼─────────┴──────────────────┴───────┼─────────┐   │
│  │         │        Private Subnets (Multiple AZs)        │   │
│  │         │                                       │       │   │
│  │    ┌────▼──────┐                          ┌────▼─────┐ │   │
│  │    │ Database  │◄─────────────────────────┤   Web    │ │   │
│  │    │ Instance  │    (Port 3306/Custom)    │ Instance │ │   │
│  │    └───────────┘                          └──────────┘ │   │
│  └─────────────────────────────────────────────────────────┘   │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘

Security Flow:
• Internet → Web Instances (HTTP/HTTPS)
• Your IP → Bastion (SSH)
• Bastion → Web/DB Instances (SSH)
• Web → Database (Port 3306)
• Private Instances → Internet (via NAT Gateway for updates)
```

## 🏗️ Infrastructure Components

### VPC Configuration
- **CIDR Block:** 10.0.0.0/16
- **DNS Support:** Enabled
- **DNS Hostnames:** Enabled
- **Multi-AZ Deployment:** Yes (configurable)

### Subnets
- **Public Subnets:** Host web servers, bastion hosts, and NAT gateways
- **Private Subnets:** Host database instances
- **CIDR Allocation:** Automated using `cidrsubnet()` function
- **High Availability:** Subnets distributed across multiple availability zones

### EC2 Instances
- **Bastion Hosts:** Jump boxes for secure SSH access (in public subnets with EIPs)
- **Web Servers:** Application tier in public subnets
- **Database Servers:** Data tier in private subnets
- **AMI:** Latest Ubuntu 22.04 LTS (Jammy Jellyfish)
- **Instance Type:** t2.micro (configurable)

### Security Groups
1. **Bastion Security Group:**
   - Inbound: SSH (port 22) from your IP or 0.0.0.0/0
   - Outbound: SSH to web and database instances, HTTPS for updates

2. **Web Security Group:**
   - Inbound: HTTP (80), HTTPS (443) from internet, SSH from bastion
   - Outbound: Database port (3306) to DB instances, all traffic to internet

3. **Database Security Group:**
   - Inbound: SSH from bastion, database port (3306) from web instances
   - Outbound: HTTP/HTTPS for updates

### Networking
- **Internet Gateway:** For public subnet internet access
- **NAT Gateways:** One per AZ for private subnet outbound traffic
- **Route Tables:** Separate routing for public and private subnets
- **Elastic IPs:** For bastion hosts and NAT gateways

## 🔧 Prerequisites

### Required Software
- **Terraform:** Version 1.0 or higher
  ```bash
  # Verify installation
  terraform version
  ```

- **AWS CLI:** Version 2.x
  ```bash
  # Verify installation
  aws --version
  ```

### AWS Account Setup

1. **Create an AWS Account** (if you don't have one)

2. **Create an IAM User with Required Permissions:**
   - Sign in to AWS Console
   - Navigate to IAM → Users → Add User
   - Enable "Programmatic access"
   - Attach the following policies (or create a custom policy with these permissions):
     - `AmazonVPCFullAccess`
     - `AmazonEC2FullAccess`
     - Or use `AdministratorAccess` for testing (not recommended for production)

3. **Configure AWS CLI:**
   ```bash
   aws configure
   ```
   Enter your:
   - AWS Access Key ID
   - AWS Secret Access Key
   - Default region (e.g., `us-east-2`)
   - Default output format (e.g., `json`)

4. **Verify AWS Configuration:**
   ```bash
   aws sts get-caller-identity
   ```

### Required IAM Permissions
Your IAM user needs permissions to create/modify:
- VPCs, Subnets, Route Tables
- Internet Gateways, NAT Gateways
- Elastic IPs
- EC2 Instances, Security Groups, Key Pairs
- AMI data source access

## 🚀 Deployment Instructions

### 1. Clone or Download the Project
```bash
git clone <your-repository-url>
cd <project-directory>
```

### 2. Review and Customize Variables

Edit `variables.tf` or create a `terraform.tfvars` file:

```hcl
# terraform.tfvars (create this file)

region        = "us-east-2"        # AWS region
project_name  = "my-vpc-project"   # Project name prefix
instance_type = "t2.micro"         # EC2 instance type

# Security: Restrict bastion SSH access to your IP
my_ip = "203.0.113.0/32"          # Your public IP with /32

# Availability Zones (optional)
input_az = false                   # Set to true to use custom AZs
az       = ["us-east-2a", "us-east-2b"]  # Custom AZs if input_az = true

# Ports (usually don't need to change)
http_port  = 80
https_port = 443
ssh_port   = 22
db_port    = 3306  # MySQL/MariaDB default
```

**Important: Setting `my_ip`**

For enhanced security, set your public IP address:

```bash
# Find your public IP
curl ifconfig.me

# Add to terraform.tfvars
my_ip = "<your-ip>/32"  # Example: "203.0.113.45/32"
```

If not set, bastion will accept SSH from anywhere (0.0.0.0/0) - not recommended for production!

### 3. Initialize Terraform
```bash
terraform init
```
This downloads the required provider plugins (AWS).

### 4. Review the Execution Plan
```bash
terraform plan
```
Review the resources that will be created. Ensure everything looks correct.

### 5. Deploy the Infrastructure
```bash
terraform apply
```
Type `yes` when prompted to confirm.

Deployment typically takes 5-10 minutes depending on the number of availability zones.

### 6. Save Important Outputs
```bash
# View all outputs
terraform output

# Save SSH key path
terraform output -raw ssh_private_key_path

# View bastion IPs
terraform output bastion_eips

# View web instance IPs
terraform output web_instance_ip
```

## 🔐 Accessing Your Instances

### SSH Key Files
After deployment, two files are created:
- `emagetech-key.pem` - Private key (chmod 400)
- `emagetech-key.pub` - Public key

### Connecting to Bastion Host
```bash
# Get bastion IP
BASTION_IP=$(terraform output -json bastion_eips | jq -r '.[0]')

# Connect to bastion
ssh -i emagetech-key.pem ubuntu@$BASTION_IP
```

### Connecting to Web Instances
```bash
# Option 1: Direct SSH (instances in public subnet with public IPs)
WEB_IP=$(terraform output -json web_instance_ip | jq -r '.[0]')
ssh -i emagetech-key.pem ubuntu@$WEB_IP

# Option 2: Via bastion (more secure)
ssh -i emagetech-key.pem -J ubuntu@$BASTION_IP ubuntu@<web-private-ip>
```

### Connecting to Database Instances
Database instances are in private subnets and only accessible via bastion:

```bash
# Get DB private IP
DB_IP=$(terraform output -json db_instance_ip | jq -r '.[0]')

# Connect through bastion
ssh -i emagetech-key.pem -J ubuntu@$BASTION_IP ubuntu@$DB_IP
```

### Using SSH Config (Recommended)
Create/edit `~/.ssh/config`:

```
Host bastion
    HostName <bastion-eip>
    User ubuntu
    IdentityFile /path/to/emagetech-key.pem

Host web-1
    HostName <web-private-ip>
    User ubuntu
    IdentityFile /path/to/emagetech-key.pem
    ProxyJump bastion

Host db-1
    HostName <db-private-ip>
    User ubuntu
    IdentityFile /path/to/emagetech-key.pem
    ProxyJump bastion
```

Then simply:
```bash
ssh bastion
ssh web-1
ssh db-1
```

## 🧪 Testing the Infrastructure

### 1. Test Web Server Connectivity
```bash
# Get web instance public IP
WEB_IP=$(terraform output -json web_instance_ip | jq -r '.[0]')

# Test HTTP connectivity (after setting up a web server)
curl http://$WEB_IP
```

### 2. Verify Security Group Rules
```bash
# SSH to bastion
ssh -i emagetech-key.pem ubuntu@$BASTION_IP

# From bastion, SSH to web instance
ssh ubuntu@<web-private-ip>

# From bastion, SSH to database instance
ssh ubuntu@<db-private-ip>
```

### 3. Test Database Connectivity
```bash
# SSH to web instance
# Try connecting to database instance on port 3306
telnet <db-private-ip> 3306
```

## 📊 Outputs Reference

| Output | Description |
|--------|-------------|
| `vpc_id` | VPC identifier |
| `web_instance_ip` | Public IP addresses of web instances |
| `bastion_eips` | Elastic IP addresses for bastion hosts |
| `db_instance_ip` | Private IP addresses of database instances |
| `aws_availability_zones` | Availability zones used |
| `ssh_key_name` | Name of the SSH key pair |
| `ssh_private_key_path` | Path to private SSH key (sensitive) |

## 🔄 Managing the Infrastructure

### Viewing State
```bash
# List all resources
terraform state list

# Show specific resource
terraform state show aws_instance.web[0]
```

### Updating Infrastructure
1. Modify `.tf` files or variables
2. Run `terraform plan` to preview changes
3. Run `terraform apply` to apply changes

### Destroying Infrastructure
```bash
# Preview what will be destroyed
terraform plan -destroy

# Destroy all resources
terraform destroy
```

Type `yes` when prompted. This will delete all created resources.

⚠️ **Warning:** This action is irreversible!

## 💰 Cost Considerations

Approximate AWS costs (us-east-2 region, as of 2025):

| Resource | Quantity | Est. Monthly Cost |
|----------|----------|-------------------|
| EC2 t2.micro instances | 3 per AZ | ~$9/month per instance |
| NAT Gateway | 1 per AZ | ~$32/month per gateway |
| Elastic IPs | 1 per AZ (bastion) | Free when attached |
| Data transfer | Variable | Varies |

**Example:** 3 AZs deployment ≈ $150-200/month

**Cost Optimization Tips:**
- Use 1-2 AZs for testing instead of 3
- Stop EC2 instances when not in use
- Delete NAT Gateways for dev/test (use bastion for outbound access)
- Set `input_az = true` and specify fewer AZs

## 🛡️ Security Best Practices

✅ **Implemented:**
- Private subnets for database instances
- Bastion host as single point of SSH entry
- Security groups following principle of least privilege
- SSH key pair with 4096-bit RSA encryption
- Private key with restricted file permissions (0400)

⚠️ **Additional Recommendations:**
- Set `my_ip` variable to restrict bastion access
- Enable VPC Flow Logs for network monitoring
- Use AWS Systems Manager Session Manager instead of SSH
- Implement AWS Secrets Manager for sensitive data
- Enable CloudTrail for audit logging
- Use AWS Config for compliance monitoring
- Rotate SSH keys regularly
- Enable MFA for AWS account

## 🐛 Troubleshooting

### Issue: "Error creating VPC"
**Solution:** Check AWS credentials and IAM permissions

### Issue: "No availability zones available"
**Solution:** Verify the region in `variables.tf` has available AZs

### Issue: "Cannot connect to bastion"
**Solution:** 
- Verify security group allows your IP
- Check Elastic IP is attached
- Verify SSH key permissions: `chmod 400 emagetech-key.pem`

### Issue: "Terraform state locked"
**Solution:** 
```bash
# Force unlock (use carefully)
terraform force-unlock <lock-id>
```

### Issue: Instance AMI not found
**Solution:** The Ubuntu AMI filter might need updating. Check AWS console for latest AMI ID.

## 📚 File Structure

```
.
├── main.tf              # Provider configuration
├── variables.tf         # Input variables
├── vpc.tf              # VPC, subnets, networking
├── ec2.tf              # EC2 instances and SSH keys
├── sec-group.tf        # Security group rules
├── data.tf             # Data sources (AMI, AZs)
├── output.tf           # Output values
├── terraform.tfvars    # Variable values (create this)
├── emagetech-key.pem   # Generated private key
└── emagetech-key.pub   # Generated public key
```

## 🎯 Skills Demonstrated

- ✅ Custom VPC creation and configuration
- ✅ Multi-AZ subnet design (public and private)
- ✅ Security group configuration and rule management
- ✅ EC2 instance provisioning and management
- ✅ Terraform state management
- ✅ Dynamic resource creation with `count`
- ✅ Data sources for AMI and AZ discovery
- ✅ Automated SSH key generation
- ✅ NAT Gateway and Internet Gateway configuration
- ✅ Route table management
- ✅ Infrastructure as Code (IaC) best practices

## 🤝 Contributing

This is a portfolio project. Suggestions and improvements are welcome!

## 📄 License

This project is open source and available for educational purposes.

## 👤 Author

**Your Name**
- Portfolio: [your-portfolio-url]
- LinkedIn: [your-linkedin]
- GitHub: [your-github]

---

**Note:** This is a demonstration project for learning and portfolio purposes. For production use, implement additional security measures, monitoring, and backup strategies.