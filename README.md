# 🚀 VProfile on AWS using Terraform

Deploying the VProfile Java application on AWS using **Terraform** with a production-style architecture using AWS managed services.

---

# 📖 Project Overview

This project demonstrates how to provision and deploy the **VProfile** application on AWS using **Infrastructure as Code (IaC)** with Terraform.

The infrastructure follows AWS best practices by placing the application servers inside private subnets behind an Application Load Balancer while leveraging AWS managed services for the backend components.

---

# 🏗️ Architecture

![VProfile Architecture](VProfile-Terraform-Architecture.png)

---

# ⚙️ Architecture Components

## Networking

- Amazon VPC
- Public & Private Subnets
- Internet Gateway
- NAT Gateway
- Route Tables

## Compute

- 2 × EC2 Instances (Apache Tomcat 9)
- Bastion Host
- Application Load Balancer

## Managed Services

- Amazon RDS (MySQL 8.0)
- Amazon MQ (RabbitMQ)
- Amazon ElastiCache (Memcached)

## DNS

- Amazon Route 53 Private Hosted Zone

## Security

- Security Groups
- Private Networking
- Bastion Host for administrative access

---

# ☁️ AWS Services Used

| Service | Purpose |
|----------|---------|
| Amazon VPC | Network Isolation |
| Amazon EC2 | Application Servers |
| Application Load Balancer | Traffic Distribution |
| Amazon RDS | Managed MySQL Database |
| Amazon MQ | Managed RabbitMQ |
| Amazon ElastiCache | Managed Memcached |
| Amazon Route 53 | Private DNS |
| NAT Gateway | Outbound Internet Access |
| Internet Gateway | Public Internet Access |
| Security Groups | Firewall Rules |
| IAM | Access Management |
| Elastic IP | NAT Gateway Public IP |

---

# 📌 Application Flow

```text
Internet Users
        │
        ▼
Application Load Balancer
        │
 ┌──────┴──────┐
 ▼             ▼
App01       App02
 │  \       /  │
 │   \     /   │
 ▼    ▼   ▼    ▼
Amazon RDS
Amazon MQ
Amazon ElastiCache
```

Both application servers access all backend services through private networking.

---

# 📂 Terraform Resources

The infrastructure provisions resources including:

- VPC
- Public Subnets
- Private Subnets
- Internet Gateway
- NAT Gateway
- Route Tables
- Security Groups
- Application Load Balancer
- Target Group
- EC2 Instances
- Amazon RDS
- Amazon MQ
- Amazon ElastiCache
- Route 53 Private Hosted Zone
- IAM Roles
- Elastic IPs

---

# 🚀 Deployment

Initialize Terraform

```bash
terraform init
```

Review the execution plan

```bash
terraform plan
```

Deploy the infrastructure

```bash
terraform apply
```

Destroy all resources

```bash
terraform destroy
```

---

# ✨ Features

- Infrastructure as Code (Terraform)
- Production-style AWS Architecture
- Multi-AZ Deployment
- Private Application Tier
- Managed Database Service
- Managed RabbitMQ Service
- Managed Cache Service
- Route53 Private DNS
- Security Group Isolation
- Bastion Host Administration
- Reusable Terraform Modules

---

# 📄 Documentation

This repository also includes:

- 📘 Terraform Reference Guide
- 📘 Deployment Runbook
- 📊 Project Presentation
- 🖼️ Architecture Diagram

---

# 📈 Future Improvements

- Auto Scaling Group
- HTTPS using ACM
- AWS WAF
- CloudWatch Monitoring
- SNS Notifications
- CI/CD using GitHub Actions
- Terraform Remote State (S3 + DynamoDB)

---

# 👨‍💻 Author

**Yousef Salem**

![VProfile Architecture](VProfile-Terraform-Architecture.png)
DevOps Engineer

- AWS Cloud
- Terraform
- Linux
- Docker
- Kubernetes
- Ansible

---

## ⭐ If you found this project useful, consider giving it a Star.
