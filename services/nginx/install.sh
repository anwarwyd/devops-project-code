#!/usr/bin/bash

git clone https://github.com/azrics/devops-project-code.git

cd devops-project-code/services/nginx/scripts

chmod +x nginx_configure.sh
./nginx_configure.sh <install|destroy> <domain1> <domain2>