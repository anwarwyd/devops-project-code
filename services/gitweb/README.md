# Gitweb on Ubuntu Setup & Configuration Guide

This guide walks through setting up Gitweb with Apache on Ubuntu in sequential order: initializing your Git storage, installing the software, enabling Apache modules, and pushing code.

Gitweb CGI, conf and static files are as follows:
- Main CGI script (generated index page): `/usr/share/gitweb/gitweb.cgi`
- Static assets (CSS, JS, logos): `/usr/share/gitweb/static/`
- Apache URL mapping config: `/etc/apache2/conf-available/gitweb.conf`
- Gitweb Settings: `/etc/gitweb.conf`

**How we implemented Repo commit checks?**
```bash
curl -X GET "https://api.github.com/repos/{owner}/{repo}/commits?per_page=1" \
  -H "Accept: application/vnd.github+json" \
  -H "Authorization: Bearer YOUR_GITHUB_TOKEN" \
  -H "User-Agent: nexverse-learning-lms"
```

---

## Step 1: Initialize Your Git Repository Directory

**`git init` is required before a project will appear in Gitweb.** Gitweb only reads **bare** Git repositories (repositories without a working tree, ending in `.git`). 

Create your storage root and initialize your first repository before starting the web server:

* **1. Create the root directory and a bare project folder:**
  ```bash
  sudo mkdir -p /var/lib/git/my-project.git
  ```

* **2. Initialize the bare Git repository:**
  You must use the `--bare` flag so Gitweb can read the Git objects directly.
  ```bash
  sudo git init --bare /var/lib/git/my-project.git
  ```

* **3. Set the project description:**
  Gitweb displays this text on the main project list page.
  ```bash
  echo "My awesome project description" | sudo tee /var/lib/git/my-project.git/description
  ```

* **4. Set the repository owner (Optional):**
  Changes the "Owner" column in Gitweb from `www-data` to your name.
  ```bash
  sudo git config --file /var/lib/git/my-project.git/config gitweb.owner "John Doe"
  ```

* **5. Enable Gitweb export (Optional):**
  Required only if you enable `$export_ok = "git-daemon-export-ok";` in `/etc/gitweb.conf` to hide unapproved repos.
  ```bash
  sudo touch /var/lib/git/my-project.git/git-daemon-export-ok
  ```

* **6. Set permissions for Apache:**
  Ensure the web server user (`www-data`) can read the repository.
  ```bash
  sudo chown -R www-data:www-data /var/lib/git
  sudo chmod -R 755 /var/lib/git
  ```

---

## Step 2: Run the Installation Script

Now that your repository exists, run the script to install Gitweb and point it to `/var/lib/git`:

1. Make the script executable:
   ```bash
   chmod +x install_gitweb.sh
   ```
2. Run it as root:
   ```bash
   sudo ./install_gitweb.sh
   ```

---

## Step 3: Manual Apache Module Setup (Reference)

If you are not using the automated script, you must manually enable the CGI module and Gitweb configuration in Apache:

* **Enable the CGI Daemon Module (`cgid`):** Gitweb runs as a Perl CGI script and requires this module to execute.
  ```bash
  sudo a2enmod cgid
  ```
* **Enable the Gitweb Apache Config:** Maps the `/gitweb` URL path to `/usr/share/gitweb`.
  ```bash
  sudo a2enconf gitweb
  ```
* **Restart Apache:**
  ```bash
  sudo systemctl restart apache2
  ```

---

## Step 4: Verify and Push Code

1. Open your browser and go to `http://<your-server-ip>/gitweb`. You will immediately see `my-project.git` listed.
2. From your local machine, push code to the repository via SSH:
   ```bash
   git remote add origin user@<your-server-ip>:/var/lib/git/my-project.git
   git push -u origin main
   ```

# Enable HTTP Cloning on the Ubuntu Server
1. Enable required Apache modules
```bash
sudo a2enmod cgid alias env
```
2. Create an Apache configuration for Git HTTP
```bash
sudo tee /etc/apache2/conf-available/git-http.conf << 'EOF'
SetEnv GIT_PROJECT_ROOT /var/lib/git
SetEnv GIT_HTTP_EXPORT_ALL
ScriptAlias /git/ /usr/lib/git-core/git-http-backend/

<Directory "/usr/lib/git-core">
    Options +ExecCGI -MultiViews +SymLinksIfOwnerMatch
    Require all granted
</Directory>
EOF
```
3. Enable the configuration and restart Apache
```bash
sudo a2enconf git-http
sudo systemctl restart apache2
```
4. Ensure repository permissions are correct
```bash
sudo chown -R www-data:www-data /var/lib/git
```
5. Clone repo
```bash
git clone http://<your-server-ip>/git/my-project.git
```

# Apache Basic Auth for Push
1. Create a Password file on the server. Install apache2-utils to get the `htpasswd` tool
```bash
sudo apt-get install -y apache2-utils
```
2. Create a password file and add your Git username (replace youruser with your desired username):
```bash
sudo htpasswd -c /etc/apache2/.gitpasswd youruser
```
3. Secure the password file
```bash
sudo chown root:www-data /etc/apache2/.gitpasswd
sudo chmod 640 /etc/apache2/.gitpasswd
```
4. Update Apache conf to require Auth for pushes
```
sudo tee /etc/apache2/conf-available/git-http.conf << 'EOF'
SetEnv GIT_PROJECT_ROOT /var/lib/git
SetEnv GIT_HTTP_EXPORT_ALL
ScriptAlias /git/ /usr/lib/git-core/git-http-backend/

<Directory "/usr/lib/git-core">
    Options +ExecCGI -MultiViews +SymLinksIfOwnerMatch
    Require all granted
</Directory>

# Require authentication for git push (git-receive-pack)
<Location "/git/">
    <If "%{QUERY_STRING} =~ /service=git-receive-pack/ || %{REQUEST_URI} =~ /git-receive-pack$/">
        AuthType Basic
        AuthName "Git Write Access"
        AuthUserFile /etc/apache2/.gitpasswd
        Require valid-user
    </If>
</Location>
EOF
```
5. Restart Apache 
```bash
sudo systemctl restart apache2
```
6. Push again
```bash
git push
```
