resource "aws_mq_broker" "rabbit" {
  broker_name = "${var.project}-rabbitmq"

  engine_type        = "RabbitMQ"
  engine_version     = "3.13"
  host_instance_type = "mq.m7g.medium"

  deployment_mode = var.mq_deployment_mode
  subnet_ids = var.mq_deployment_mode == "CLUSTER_MULTI_AZ" ? (
    aws_subnet.private[*].id
    ) : (
    [aws_subnet.private[0].id]
  )

  security_groups            = [aws_security_group.mq.id]
  publicly_accessible        = false
  auto_minor_version_upgrade = true

  user {
    username = var.mq_username
    password = var.mq_password
  }

  tags = { Name = "${var.project}-mq" }
}

locals {
  mq_endpoint_raw = aws_mq_broker.rabbit.instances[0].endpoints[0]
  mq_host         = split(":", replace(local.mq_endpoint_raw, "amqps://", ""))[0]
  mq_port         = 5671
}

output "step15_mq_endpoint" {
  value = local.mq_endpoint_raw
}

output "step15_mq_console" {
  value = aws_mq_broker.rabbit.instances[0].console_url
}
