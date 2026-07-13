resource "aws_route53_record" "db" {
  zone_id = aws_route53_zone.private.zone_id
  name    = "db.${var.private_zone_name}"
  type    = "CNAME"
  ttl     = 60
  records = [aws_db_instance.mysql.address]
}

resource "aws_route53_record" "cache" {
  zone_id = aws_route53_zone.private.zone_id
  name    = "cache.${var.private_zone_name}"
  type    = "CNAME"
  ttl     = 60
  records = [aws_elasticache_cluster.memcached.cluster_address]
}

resource "aws_route53_record" "mq" {
  zone_id = aws_route53_zone.private.zone_id
  name    = "mq.${var.private_zone_name}"
  type    = "CNAME"
  ttl     = 60
  records = [local.mq_host]
}

output "step17_internal_dns" {
  value = {
    db    = aws_route53_record.db.name
    cache = aws_route53_record.cache.name
    mq    = aws_route53_record.mq.name
  }
}
