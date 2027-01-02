# What runs in the VPC, and where it sends things.

resource "aws_cloudfront_distribution" "shop" {
  origin {
    domain_name = aws_lb.shop.dns_name
    origin_id   = "shop-lb"
  }
}

resource "aws_ecs_service" "web" {
  name = "shop-web"
  network_configuration {
    subnets = [aws_subnet.app.id]
  }
  load_balancer {
    target_group_arn = aws_lb_target_group.web.arn
  }
}

resource "aws_ecs_service" "worker" {
  name = "order-worker"
  network_configuration {
    subnets = [aws_subnet.app.id]
  }
}

resource "aws_sqs_queue" "orders" {
  name = "orders"
}

resource "aws_rds_cluster" "orders" {
  cluster_identifier   = "orders"
  db_subnet_group_name = aws_db_subnet_group.data.name
}

resource "aws_elasticache_cluster" "sessions" {
  cluster_id        = "sessions"
  subnet_group_name = aws_elasticache_subnet_group.data.name
}

resource "aws_cloudwatch_log_group" "web" {
  name = "/shop/web"
}

locals {
  # The worker charges cards through the payment provider, out through the NAT gateway.
  payment_endpoint = "https://api.paycore.example/v2/charges"
}
