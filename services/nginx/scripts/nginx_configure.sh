#!/bin/bash

if [[ $1 != install ]] || [[ $1 != destroy ]]; then
    echo "Usage: $0 <install|destroy> <domain1> <domain2>"
    exit 1
fi

if [[ $# -ne 3 ]]; then
    echo "Usage: $0 <install|destroy> <domain1> <domain2>"
    exit 1
fi

case $1 in
    install)
        echo "Installing Nginx configuration for $2 and $3"

        DOMAIN1=$2
        DOMAIN2=$3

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
        ;;
    destroy)
        echo "Destroying Nginx configuration for $2 and $3"

        sudo rm -f /etc/nginx/conf.d/http.conf
        sudo rm -f /etc/nginx/main.d/main.conf
        sudo rm -f /etc/nginx/sites-enabled/nexverse.conf
        sudo rm -rf /var/www/$2
        sudo rm -rf /var/www/$3
        sudo rm -f /etc/nginx/sites-available/nexverse.conf
        sudo rm -rf /etc/nginx/main.d
        ;;
    *)
        echo "Invalid action: $1. Use 'install' or 'destroy'."
        exit 1
        ;;
esac