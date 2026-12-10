resource "aws_security_group" "nginx_sg" {
  name        = "nginx-web-sg"
  description = "Allow HTTP and SSH traffic"

  ingress {
    description = "HTTP for Nginx"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Tip: Replace with your IP/32 for better security
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

#resource "aws_security_group" "test" {
#  name = ""
#  description = ""

#  ingress {} OR logic in between blocks
#  ingress {}
#  egress {}
#}