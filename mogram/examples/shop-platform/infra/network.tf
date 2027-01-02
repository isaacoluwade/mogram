# The shop's network: one VPC with public, app and data subnets, and a VPN for staff.

resource "aws_vpc" "shop" {
  cidr_block = "10.20.0.0/16"
}

resource "aws_subnet" "public" {
  vpc_id     = aws_vpc.shop.id
  cidr_block = "10.20.0.0/24"
}

resource "aws_subnet" "app" {
  vpc_id     = aws_vpc.shop.id
  cidr_block = "10.20.10.0/24"
}

resource "aws_subnet" "data" {
  vpc_id     = aws_vpc.shop.id
  cidr_block = "10.20.20.0/24"
}

resource "aws_lb" "shop" {
  name    = "shop"
  subnets = [aws_subnet.public.id]
}

resource "aws_nat_gateway" "egress" {
  subnet_id = aws_subnet.public.id
}

resource "aws_ec2_client_vpn_endpoint" "staff" {
  description = "Support staff"
}

resource "aws_ec2_client_vpn_network_association" "staff" {
  client_vpn_endpoint_id = aws_ec2_client_vpn_endpoint.staff.id
  subnet_id              = aws_subnet.app.id
}
