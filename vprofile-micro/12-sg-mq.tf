resource "aws_security_group" "mq" {
  name        = "${var.project}-mq-sg"
  description = "Amazon MQ: 5671 (AMQPS/TLS) - NOT 5672"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "AMQPS from the app. Amazon MQ is TLS-only."
    from_port       = 5671
    to_port         = 5671
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  ingress {
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion.id]
  }

  tags = { Name = "${var.project}-mq-sg" }
}
