resource "aws_instance" "app" {
  count         = var.app_count
  ami           = data.aws_ami.centos9.id
  instance_type = var.app_instance_type

  subnet_id              = aws_subnet.private[count.index % 2].id
  vpc_security_group_ids = [aws_security_group.app.id]
  key_name               = var.key_name

  user_data = templatefile("${path.module}/templates/tomcat_user_data.sh.tftpl", {
    repo_url    = var.app_repo
    repo_branch = var.app_repo_branch

    db_host     = aws_route53_record.db.name
    db_name     = var.db_name
    db_user     = var.db_username
    db_password = var.db_password

    cache_host = aws_route53_record.cache.name

    mq_host     = aws_route53_record.mq.name
    mq_port     = local.mq_port
    mq_user     = var.mq_username
    mq_password = var.mq_password

    load_schema = count.index == 0
  })

  depends_on = [
    aws_db_instance.mysql,
    aws_elasticache_cluster.memcached,
    aws_mq_broker.rabbit,
    aws_nat_gateway.nat,
    aws_route53_record.db,
    aws_route53_record.cache,
    aws_route53_record.mq,
  ]

  tags = { Name = "${var.project}-app-${count.index + 1}" }
}

output "app_private_ips" {
  description = "Hop to these from the bastion (user: centos)"
  value       = aws_instance.app[*].private_ip
}
