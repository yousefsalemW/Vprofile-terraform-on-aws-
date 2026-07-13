variable "project" {
  description = "Name prefix for every resource"
  type        = string
  default     = "vprofile"
}

variable "region" {
  type    = string
  default = "eu-north-1"
}

variable "azs" {
  description = "Two AZs. Everything is spread across both — this IS the HA."
  type        = list(string)
  default     = ["eu-north-1a", "eu-north-1b"]
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  type    = list(string)
  default = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  type    = list(string)
  default = ["10.0.11.0/24", "10.0.12.0/24"]
}

variable "key_name" {
  description = "Existing EC2 key pair name (create it in the console once)"
  type        = string
}

variable "my_ip" {
  description = "Your public IP in CIDR form, e.g. 41.x.x.x/32 — for bastion SSH"
  type        = string
}

variable "app_instance_type" {
  description = "t3.small minimum — mvn build gets OOM-killed on t3.micro"
  type        = string
  default     = "t3.small"
}

variable "app_count" {
  description = "Number of Tomcat instances. 2 = one per AZ = the HA requirement."
  type        = number
  default     = 2
}

variable "db_name" {
  type    = string
  default = "accounts"
}

variable "db_username" {
  type    = string
  default = "admin"
}

variable "db_password" {
  description = "RDS master password (8+ chars, no / @ \" or spaces)"
  type        = string
  sensitive   = true
}

variable "db_instance_class" {
  type    = string
  default = "db.t3.micro"
}

variable "db_multi_az" {
  description = "true = automatic failover to the standby in the other AZ"
  type        = bool
  default     = true
}

variable "mq_username" {
  description = "Amazon MQ user. CANNOT be 'guest' — AWS rejects it."
  type        = string
  default     = "vprofileuser"
}

variable "mq_password" {
  description = "12+ chars, no commas. AWS enforces this."
  type        = string
  sensitive   = true
}

variable "mq_deployment_mode" {
  description = "SINGLE_INSTANCE (cheap) or CLUSTER_MULTI_AZ (real HA, 3 nodes)"
  type        = string
  default     = "SINGLE_INSTANCE"
}

variable "app_repo" {
  type    = string
  default = "https://github.com/abdelrahmanonline4/sourcecodeseniorwr.git"
}

variable "app_repo_branch" {
  type    = string
  default = "Master"
}

variable "private_zone_name" {
  type    = string
  default = "vprofile.internal"
}
