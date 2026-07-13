resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
  tags   = { Name = "${var.project}-igw" }
}

output "step03_igw_id" {
  value = aws_internet_gateway.igw.id
}
