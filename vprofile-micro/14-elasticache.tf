resource "aws_elasticache_subnet_group" "main" {
  name       = "${var.project}-cache-subnet-group"
  subnet_ids = aws_subnet.private[*].id
}

resource "aws_elasticache_cluster" "memcached" {
  cluster_id           = "${var.project}-memcached"
  engine               = "memcached"
  node_type            = "cache.t3.micro"
  num_cache_nodes      = 1
  port                 = 11211
  parameter_group_name = "default.memcached1.6"

  subnet_group_name  = aws_elasticache_subnet_group.main.name
  security_group_ids = [aws_security_group.cache.id]

  tags = { Name = "${var.project}-memcached" }
}

output "step14_cache_endpoint" {
  value = aws_elasticache_cluster.memcached.cluster_address
}
