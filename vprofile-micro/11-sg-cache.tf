resource "aws_security_group" "cache" {
  name        = "${var.project}-cache-sg"
  description = "Memcached 11211 from the app only"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port       = 11211
    to_port         = 11211
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  tags = { Name = "${var.project}-cache-sg" }
}
