resource "aws_key_pair" "deployer" {
  key_name   = "nginx-deployer-key"
  public_key = file("~/.ssh/id_rsa.pub")
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

resource "aws_instance" "nginx_server" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t3.micro" # Use "t2.micro" if t3.micro isn't Free Tier in your region
  key_name               = aws_key_pair.deployer.key_name
  vpc_security_group_ids = [aws_security_group.nginx_sg.id]

  user_data = <<-EOF
              #!/bin/bash
              dnf update -y
              dnf install -y nginx
              systemctl enable nginx
              systemctl start nginx
              EOF

  tags = {
    Name = "Nginx-Web-Server"
  }
}

### Testing file()
resource "aws_instance" "tomcat_file_server" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t3.micro" # Use "t2.micro" if t3.micro isn't Free Tier in your region
  key_name               = aws_key_pair.deployer.key_name
  vpc_security_group_ids = [aws_security_group.nginx_sg.id]

  user_data = file("${path.module}/scripts/install_tomcat.sh")

  tags = {
    Name = "File-Script"
  }
}

### Testing templatefile()
resource "aws_instance" "tomcat_template_server" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t3.micro" # Use "t2.micro" if t3.micro isn't Free Tier in your region
  key_name               = aws_key_pair.deployer.key_name
  vpc_security_group_ids = [aws_security_group.nginx_sg.id]

  user_data = templatefile("${path.module}/templates/install_tomcat.sh.tftpl", {
    java_version = 10
    app_env      = "production"
  })

  tags = {
    Name = "Template-Script"
  }
}