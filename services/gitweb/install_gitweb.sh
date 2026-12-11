#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

# Ensure the script is run as root
if [ "$EUID" -ne 0 ]; then
  echo "Please run this script as root (e.g., sudo ./install_gitweb.sh)"
  exit 1
fi

echo "=== 1. Updating package list and installing Git, Gitweb, and Apache2 ==="
apt-get update -y
apt-get install -y git gitweb apache2

echo "=== 2. Enabling Apache CGI module and Gitweb configuration ==="
a2enmod cgid
a2enconf gitweb

echo "=== 3. Setting up default Git repositories directory (/var/lib/git) ==="
mkdir -p /var/lib/git
chown -R www-data:www-data /var/lib/git
chmod -R 755 /var/lib/git

echo "=== 4. Configuring /etc/gitweb.conf ==="
# Backup original config if not already backed up
if [ ! -f /etc/gitweb.conf.bak ]; then
    cp /etc/gitweb.conf /etc/gitweb.conf.bak
fi

cat << 'EOF' > /etc/gitweb.conf
# Path to git projects (<project>.git)
$projectroot = "/var/lib/git";

# Directory to use for temp files
$git_temp = "/tmp";

# Target of the home link on top of all pages
$home_link = $my_uri || "/";

# Html text to include at home page
$home_text = "indextext.html";

# File with project list; by default, simply scan the projectroot dir.
$projects_list = $projectroot;

# Stylesheet to use
@stylesheets = ("/gitweb/static/gitweb.css");

# JavaScript code for gitweb
$javascript = "/gitweb/static/gitweb.js";

# Logo to use
$logo = "/gitweb/static/git-logo.png";

# The 'favicon'
$favicon = "/gitweb/static/git-favicon.png";

# Enable blame, snapshot, and search features
$feature{'blame'}{'default'} =;
$feature{'snapshot'}{'default'} = ['zip', 'tgz'];
EOF

echo "=== 5. Restarting Apache2 service ==="
systemctl restart apache2

echo "=== Installation Complete! ==="
echo "Access Gitweb in your browser at: http://<your-server-ip>/gitweb"