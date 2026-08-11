# VProfile on AWS with Terraform

Provisioning the **VProfile** Java application on AWS entirely as code — a private application tier behind an Application Load Balancer, with every backing service handed to an AWS managed offering.

![Terraform](https://img.shields.io/badge/Terraform-7B42BC?style=flat&logo=terraform&logoColor=white)
![AWS](https://img.shields.io/badge/AWS-232F3E?style=flat&logo=amazonwebservices&logoColor=white)
![Tomcat](https://img.shields.io/badge/Tomcat%209-F8DC75?style=flat&logo=apachetomcat&logoColor=black)
![MySQL](https://img.shields.io/badge/RDS%20MySQL%208.0-4479A1?style=flat&logo=mysql&logoColor=white)
![RabbitMQ](https://img.shields.io/badge/Amazon%20MQ-FF6600?style=flat&logo=rabbitmq&logoColor=white)

---

## Architecture

![VProfile on AWS with Terraform](docs/architecture.png)

The application servers never receive traffic from the internet directly. Requests terminate at the Application Load Balancer in the public subnets and are forwarded to Tomcat instances that live in private subnets with no public IP. Those instances reach the database, message broker and cache over private networking only, and reach the internet outbound through a NAT Gateway. Administrative access goes through a bastion host.

---

## What this project demonstrates

- **Infrastructure as Code end to end** — every resource in the diagram is declared in Terraform. Nothing is clicked in the console.
- **A private application tier** — the EC2 instances hosting Tomcat have no public IP and no inbound path from the internet.
- **Managed services over self-managed ones** — MySQL, RabbitMQ and Memcached are RDS, Amazon MQ and ElastiCache rather than software installed on EC2.
- **Service discovery without hardcoded IPs** — the application resolves its backends through a Route 53 private hosted zone, so an endpoint can change without touching the application configuration.
- **Layered network security** — separate security groups per tier, each allowing only the port the tier above it needs.

---

## Architecture components

| Layer | Resources |
|---|---|
| **Networking** | Amazon VPC, public and private subnets across two Availability Zones, Internet Gateway, NAT Gateway with an Elastic IP, route tables |
| **Compute** | 2 × EC2 instances running Apache Tomcat 9, bastion host, Application Load Balancer with a target group |
| **Managed services** | Amazon RDS (MySQL 8.0), Amazon MQ (RabbitMQ), Amazon ElastiCache (Memcached) |
| **DNS** | Route 53 private hosted zone with records for the database, broker and cache endpoints |
| **Security & identity** | Security groups per tier, IAM roles and instance profiles, bastion-only administrative access |

---

## Request path

```
Internet users
      │  HTTP
      ▼
Internet Gateway  ──▶  Application Load Balancer        (public subnets)
                              │  target group
              ┌───────────────┴───────────────┐
              ▼                               ▼
           app01                           app02          (private subnets)
        Tomcat 9 · EC2                  Tomcat 9 · EC2
              └───────────────┬───────────────┘
                              ▼  private DNS · Route 53
        ┌─────────────────────┼─────────────────────┐
        ▼                     ▼                     ▼
   Amazon RDS            Amazon MQ         Amazon ElastiCache
   MySQL :3306         RabbitMQ :5672        Memcached :11211
```

Outbound traffic from the private subnets (package installs, updates) leaves through the NAT Gateway. Nothing routes inbound to the application tier except the load balancer.

---

## Repository structure

```
.
├── vprofile-micro/                      # all Terraform lives here
│   ├── *.tf                             # numbered, one concern per file
│   └── *.tftpl                          # Tomcat user-data template
├── docs/
│   └── architecture.png                 # diagram above
├── VProfile-Terraform-Full-Reference.pdf # reference guide
├── VProfile-Terraform-Runbook.pdf        # deployment runbook
├── VProfile-Terraform-on-AWS.pptx        # project presentation
└── README.md
```

The Terraform files are numbered so that reading them in order walks the stack from the network outward: VPC and subnets first, then routing, then security groups, then the managed services, then compute and the load balancer.

---

## Prerequisites

- Terraform ≥ 1.5
- An AWS account and credentials available to the provider (`aws configure`, an SSO profile, or environment variables)
- An existing EC2 key pair in the target region, for the bastion and application instances
- Permissions to create VPC, EC2, ELB, RDS, Amazon MQ, ElastiCache, Route 53 and IAM resources

---

## Deploy

> All Terraform commands run **inside `vprofile-micro/`**, not from the repository root.

```bash
git clone https://github.com/yousefsalemW/Vprofile-terraform-on-aws-.git
cd Vprofile-terraform-on-aws-/vprofile-micro

terraform init      # download providers
terraform plan      # review every resource before it is created
terraform apply     # provision the stack
```

Tear the environment down when you are finished:

```bash
terraform destroy
```

---

## Accessing the application

1. Take the load balancer DNS name from the Terraform output (or the EC2 console) and open it in a browser.
2. Give the instances a few minutes after `apply` — user data installs Tomcat and deploys the application before the target group reports healthy.
3. For administrative access, SSH to the bastion host, then from the bastion to `app01` / `app02` by their private addresses. The application instances accept SSH from the bastion security group only.

---

## Operating notes

- **State is stored locally.** `terraform.tfstate` is written next to the configuration and contains sensitive values, including database credentials. Keep it out of Git and back it up separately. Moving to an S3 backend with state locking is on the roadmap below.
- **This stack costs money while it runs.** The NAT Gateway, RDS instance, Amazon MQ broker and ElastiCache cluster all bill hourly whether or not traffic reaches them. Run `terraform destroy` when you are not demonstrating the project.
- **Two Availability Zones** are used for the subnets and the load balancer. The managed services are single-instance unless their Multi-AZ option is enabled.

---

## Security

**Implemented in this repository**

- Application instances in private subnets with no public IP and no inbound internet path
- One security group per tier, each opening only the port the tier above it requires
- Bastion host as the single administrative entry point
- Outbound-only internet access from private subnets, through the NAT Gateway
- IAM roles and instance profiles rather than access keys on instances

**Not yet implemented**

- HTTPS — the load balancer serves HTTP; ACM and a TLS listener are on the roadmap
- Secrets management — database credentials are passed as Terraform variables, not through Secrets Manager or SSM Parameter Store
- Remote state with locking
- VPC Flow Logs, CloudTrail and GuardDuty

---

## Roadmap

- [ ] Auto Scaling Group for the application tier
- [ ] HTTPS with AWS Certificate Manager
- [ ] AWS WAF in front of the load balancer
- [ ] CloudWatch metrics, logs and alarms, with SNS notifications
- [ ] CI/CD with GitHub Actions (`fmt` → `validate` → `plan` on pull request, `apply` on merge)
- [ ] Remote state in S3 with native state locking
- [ ] Secrets Manager for database and broker credentials

---

## Documentation

| File | Contents |
|---|---|
| `VProfile-Terraform-Full-Reference.pdf` | Reference guide to the Terraform configuration |
| `VProfile-Terraform-Runbook.pdf` | Step-by-step deployment runbook |
| `VProfile-Terraform-on-AWS.pptx` | Project presentation |

---

## Author

**Yousef Salem** — DevOps Engineer
AWS · Terraform · Linux · Docker · Kubernetes · Ansible

If this project was useful to you, a star is appreciated.
