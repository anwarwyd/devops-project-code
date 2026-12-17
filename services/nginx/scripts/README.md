### Prerequisites
- Connect to AWS and Launch EC2 manually.
- Enable port 80 in SG
- Enter A record for the domains in DNS provider
- Must have a shell access over web or over a ssh client.
- Install Nginx manually
- Configure nginx with Include directive for main and http. Comment out server_tokens directive.
- Add the domain name in `nginx/sites-available/server.conf`

### Execution
1. Move the script into the instance home folder by doing `git clone https://github.com/azrics/devops-project-code.git`
2. Give execute bit on for the script. `chmod +x file_name`
3. Navigate to `scripts` and run the script using `./nginx_configure.sh`

### Testing
1. Verify the automation by `curl $DOMAIN1`
