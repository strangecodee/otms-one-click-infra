locals {
  has_https = var.acm_certificate_arn != ""

  target_groups = {
    frontend   = { port = 3000, path = null, priority = null }
    employee   = { port = 8080, path = "/employee/*", priority = 10 }
    attendance = { port = 8081, path = "/attendance/*", priority = 20 }
    salary     = { port = 8082, path = "/salary/*", priority = 30 }
  }

  backend_routes = {
    for k, v in local.target_groups : k => v if v.path != null
  }
}

resource "aws_lb" "this" {
  name               = "${var.name_prefix}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.alb_sg_id]
  subnets            = var.public_subnet_ids

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-alb"
  })
}

resource "aws_lb_target_group" "this" {
  for_each = local.target_groups
  name     = "${var.name_prefix}-${each.key}-tg"
  port     = each.value.port
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path                = lookup(var.health_check_paths, each.key, "/")
    protocol            = "HTTP"
    matcher             = "200-399"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = merge(var.tags, {
    Name    = "${var.name_prefix}-${each.key}-tg"
    Service = each.key
  })
}

# HTTP Listener: redirect to HTTPS if cert is provided, otherwise forward to frontend
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"

  dynamic "default_action" {
    for_each = local.has_https ? [1] : []
    content {
      type = "redirect"
      redirect {
        port        = "443"
        protocol    = "HTTPS"
        status_code = "HTTP_301"
      }
    }
  }

  dynamic "default_action" {
    for_each = local.has_https ? [] : [1]
    content {
      type             = "forward"
      target_group_arn = aws_lb_target_group.this["frontend"].arn
    }
  }
}

# HTTPS Listener (created when acm_certificate_arn is set)
resource "aws_lb_listener" "https" {
  count             = local.has_https ? 1 : 0
  load_balancer_arn = aws_lb.this.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = var.acm_certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this["frontend"].arn
  }
}

# Path-based routing rules on the active primary listener (HTTPS if enabled, else HTTP)
resource "aws_lb_listener_rule" "backend_routes" {
  for_each     = local.backend_routes
  listener_arn = local.has_https ? aws_lb_listener.https[0].arn : aws_lb_listener.http.arn
  priority     = each.value.priority

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this[each.key].arn
  }

  condition {
    path_pattern {
      values = [each.value.path]
    }
  }
}

