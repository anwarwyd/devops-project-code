#!/bin/bash #shebang

if [[ $# -ne 2 ]]; then
    echo "Usage: $0 <domain1> <domain2>"
    exit 1
fi

DOMAIN1=$1
DOMAIN2=$2

# git clone https://github.com/devops-project-code.git /home/ubuntu/devops-project-code

sudo mkdir -p /var/www/$DOMAIN1
sudo mkdir -p /var/www/$DOMAIN2

sudo mkdir -p /etc/nginx/main.d

sudo ln -s /home/ubuntu/devops-project-code/services/nginx/conf.d/http.conf /etc/nginx/conf.d/http.conf
sudo ln -s /home/ubuntu/devops-project-code/services/nginx/main.d/main.conf /etc/nginx/main.d/main.conf
sudo ln -s /home/ubuntu/devops-project-code/services/nginx/sites-available/nexverse.conf /etc/nginx/sites-available/nexverse.conf

# Add the Include directive to the main nginx.conf file
# if ! grep -q "include /etc/nginx/main.d/*.conf;" /etc/nginx/nginx.conf; then
#     echo "include /etc/nginx/main.d/*.conf;" >> /etc/nginx/nginx.conf
# fi

sudo ln -s /home/ubuntu/devops-project-code/services/nginx/static/site1 /var/www/$DOMAIN1
sudo ln -s /home/ubuntu/devops-project-code/services/nginx/static/site2 /var/www/$DOMAIN2

sudo ln -s /etc/nginx/sites-available/nexverse.conf /etc/nginx/sites-enabled/nexverse.conf

sudo chmod o+x /home/ubuntu 

sudo systemctl reload nginx

# Testing
curl -I http://$DOMAIN1
curl -I http://$DOMAIN2