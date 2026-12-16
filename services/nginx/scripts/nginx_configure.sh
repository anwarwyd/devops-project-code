#!/bin/bash #shebang

DOMAIN1=devops.nexverselearning.com
DOMAIN2=lab.nexverselearning.com

# git clone https://github.com/devops-project-code.git /home/ubuntu/devops-project-code

mkdir -p /var/www/$DOMAIN1
mkdir -p /var/www/$DOMAIN2

mkdir -p /etc/nginx/main.d

ln -s /home/ubuntu/devops-project-code/services/nginx/conf.d/http.conf /etc/nginx/conf.d/http.conf
ln -s /home/ubuntu/devops-project-code/services/nginx/main.d/main.conf /etc/nginx/main.d/main.conf
ln -s /home/ubuntu/devops-project-code/services/nginx/sites-available/nexverse.conf /etc/nginx/sites-available/nexverse.conf

# Add the Include directive to the main nginx.conf file
# if ! grep -q "include /etc/nginx/main.d/*.conf;" /etc/nginx/nginx.conf; then
#     echo "include /etc/nginx/main.d/*.conf;" >> /etc/nginx/nginx.conf
# fi

ln -s /home/ubuntu/devops-project-code/services/nginx/static/$DOMAIN1 /var/www/$DOMAIN1
ln -s /home/ubuntu/devops-project-code/services/nginx/static/$DOMAIN2 /var/www/$DOMAIN2

ln -s /etc/nginx/sites-available/nexverse.conf /etc/nginx/sites-enabled/nexverse.conf

chmod o+x /home/ubuntu 

sudo systemctl reload nginx
sudo systemctl status nginx

# Testing
curl -I http://$DOMAIN1
curl -I http://$DOMAIN2