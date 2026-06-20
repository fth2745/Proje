# Load Balancer için Güvenlik Grubu (Sadece Dışarıdan 80'e izin)
resource "aws_security_group" "alb_sg" {
  name        = "dual-cloud-alb-sg"
  description = "Allow HTTP traffic from internet to ALB"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# EC2'lar için Güvenlik Grubu (Sadece ALB'den 80'e izin)
resource "aws_security_group" "ec2_sg" {
  name        = "dual-cloud-ec2-sg"
  description = "Allow HTTP traffic ONLY from ALB"
  vpc_id      = var.vpc_id

  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Application Load Balancer (ALB)
resource "aws_lb" "web" {
  name               = "dual-cloud-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = var.public_subnet_ids
}

# ALB Target Group
resource "aws_lb_target_group" "web_tg" {
  name     = "dual-cloud-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id
}

# ALB Listener
resource "aws_lb_listener" "web_listener" {
  load_balancer_arn = aws_lb.web.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web_tg.arn
  }
}

# EC2 Instance'lar için Launch Template
resource "aws_launch_template" "web" {
  name_prefix   = "dual-cloud-web-"
  image_id      = var.ami_id
  instance_type = var.instance_type

  network_interfaces {
    associate_public_ip_address = true
    security_groups             = [aws_security_group.ec2_sg.id]
  }

  user_data = base64encode(<<-EOF
              #!/bin/bash
              apt-get update -y
              apt-get install -y apache2
              systemctl start apache2
              systemctl enable apache2
              echo "<h1>Merhaba! Dual-Cloud Projesi Calisiyor!</h1><p>Gelen Istek IP: $(hostname -f)</p>" > /var/www/html/index.html
              EOF
  )
}

# Auto Scaling Group (ASG)
resource "aws_autoscaling_group" "web_asg" {
  vpc_zone_identifier = var.private_subnet_ids
  target_group_arns   = [aws_lb_target_group.web_tg.arn]
  desired_capacity    = 2
  max_size            = 4
  min_size            = 2

  launch_template {
    id      = aws_launch_template.web.id
    version = "$Latest"
  }
}
