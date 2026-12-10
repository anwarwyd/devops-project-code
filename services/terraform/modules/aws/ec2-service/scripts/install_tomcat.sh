#!/bin/bash
yum update -y
yum install -y java-17-amazon-corretto tomcat
systemctl enable --now tomcat