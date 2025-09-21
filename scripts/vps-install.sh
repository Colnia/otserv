#!/bin/bash

################################################################################
# Tibia 8.0 Server GitHub-based Installation Script
# Clones complete server from GitHub and sets up on VPS
################################################################################

set -e

# Configuration
GITHUB_REPO="Colnia/otserv"
INSTALL_DIR="/home/tibia-server"
BRANCH="main"

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_message() {
    echo -e "${2}[$(date '+%Y-%m-%d %H:%M:%S')] $1${NC}"
}

print_header() {
    echo ""
    echo -e "${BLUE}################################################################################${NC}"
    echo -e "${BLUE}# $1${NC}"
    echo -e "${BLUE}################################################################################${NC}"
    echo ""
}

# Check if running as root
if [[ $EUID -ne 0 ]]; then
   print_message "This script must be run as root (use sudo)" "$RED"
   exit 1
fi

print_header "Tibia 8.0 Server Installation from GitHub"

# Get user configuration
read -p "Enter your GitHub repository (default: $GITHUB_REPO): " USER_REPO
GITHUB_REPO=${USER_REPO:-$GITHUB_REPO}

read -p "Enter your server name: " SERVER_NAME
read -p "Enter your domain (or press Enter to skip): " DOMAIN_NAME
read -p "Enter admin email: " ADMIN_EMAIL
read -p "Enter MySQL root password: " -s MYSQL_ROOT_PASS
echo ""
read -p "Enter MySQL tibia password: " -s MYSQL_TIBIA_PASS
echo ""

print_header "Step 1: System Update & Base Dependencies"

apt-get update -y
apt-get upgrade -y

# Install Git and basic tools
apt-get install -y \
    git \
    wget \
    curl \
    zip \
    unzip \
    screen \
    htop \
    ufw \
    fail2ban

print_header "Step 2: Installing Docker & Docker Compose"

# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sh get-docker.sh

# Install Docker Compose
curl -L "https://github.com/docker/compose/releases/download/v2.20.0/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose

# Enable Docker service
systemctl enable docker
systemctl start docker

print_message "Docker installed successfully" "$GREEN"

print_header "Step 3: Cloning Server from GitHub"

# Clone the repository
cd /home
git clone https://github.com/${GITHUB_REPO}.git tibia-server
cd $INSTALL_DIR

print_message "Repository cloned successfully" "$GREEN"

print_header "Step 4: Configuring Server"

# Update configuration files
sed -i "s/serverName = .*/serverName = \"$SERVER_NAME\"/g" config/config.lua
sed -i "s/ownerEmail = .*/ownerEmail = \"$ADMIN_EMAIL\"/g" config/config.lua
sed -i "s/motd = .*/motd = \"Welcome to $SERVER_NAME!\"/g" config/config.lua

# Update database passwords in docker-compose.yml
sed -i "s/MYSQL_ROOT_PASSWORD: .*/MYSQL_ROOT_PASSWORD: $MYSQL_ROOT_PASS/g" docker-compose.yml
sed -i "s/MYSQL_PASSWORD: .*/MYSQL_PASSWORD: $MYSQL_TIBIA_PASS/g" docker-compose.yml
sed -i "s/tibia123/$MYSQL_TIBIA_PASS/g" docker-compose.yml
sed -i "s/tibia123/$MYSQL_TIBIA_PASS/g" config/config.lua

print_message "Configuration updated" "$GREEN"

print_header "Step 5: Setting Up Firewall"

# Configure UFW
ufw --force enable
ufw allow 22/tcp    # SSH
ufw allow 80/tcp    # HTTP
ufw allow 443/tcp   # HTTPS
ufw allow 7171/tcp  # Game port
ufw allow 7172/tcp  # Login port
ufw allow 8080/tcp  # phpMyAdmin (optional)
ufw reload

print_message "Firewall configured" "$GREEN"

print_header "Step 6: Creating Management Scripts"

# Create start script
cat > $INSTALL_DIR/start.sh << 'EOF'
#!/bin/bash
cd /home/tibia-server
docker-compose up -d
echo "Server started!"
echo "Checking status..."
docker-compose ps
EOF

# Create stop script
cat > $INSTALL_DIR/stop.sh << 'EOF'
#!/bin/bash
cd /home/tibia-server
docker-compose down
echo "Server stopped!"
EOF

# Create restart script
cat > $INSTALL_DIR/restart.sh << 'EOF'
#!/bin/bash
cd /home/tibia-server
docker-compose restart
echo "Server restarted!"
docker-compose ps
EOF

# Create logs script
cat > $INSTALL_DIR/logs.sh << 'EOF'
#!/bin/bash
cd /home/tibia-server
echo "Select service to view logs:"
echo "1) TFS Server"
echo "2) Website"
echo "3) MySQL"
echo "4) All services"
read -p "Choice: " choice

case $choice in
    1) docker-compose logs -f tfs ;;
    2) docker-compose logs -f website ;;
    3) docker-compose logs -f mysql ;;
    4) docker-compose logs -f ;;
    *) echo "Invalid choice" ;;
esac
EOF

# Create backup script
cat > $INSTALL_DIR/backup.sh << 'EOF'
#!/bin/bash
BACKUP_DIR="/home/tibia-server/backups"
DATE=$(date +%Y%m%d_%H%M%S)

mkdir -p $BACKUP_DIR/$DATE

# Backup database
docker-compose exec -T mysql mysqldump -uroot -p$MYSQL_ROOT_PASS tibia > $BACKUP_DIR/$DATE/database.sql

# Backup server data
tar czf $BACKUP_DIR/$DATE/server_data.tar.gz server/data/

# Backup website
tar czf $BACKUP_DIR/$DATE/website.tar.gz website/

echo "Backup completed: $BACKUP_DIR/$DATE"

# Keep only last 7 days
find $BACKUP_DIR -type d -mtime +7 -exec rm -rf {} \; 2>/dev/null
EOF

chmod +x $INSTALL_DIR/*.sh

print_message "Management scripts created" "$GREEN"

print_header "Step 7: Starting Docker Containers"

# Build and start containers
cd $INSTALL_DIR
docker-compose build
docker-compose up -d

# Wait for MySQL to be ready
print_message "Waiting for MySQL to initialize..." "$YELLOW"
sleep 30

print_message "Docker containers started" "$GREEN"

print_header "Step 8: Setting Up Systemd Service"

# Create systemd service
cat > /etc/systemd/system/tibia-server.service << 'EOF'
[Unit]
Description=Tibia 8.0 Server (Docker)
After=docker.service
Requires=docker.service

[Service]
Type=oneshot
RemainAfterExit=yes
WorkingDirectory=/home/tibia-server
ExecStart=/usr/local/bin/docker-compose up -d
ExecStop=/usr/local/bin/docker-compose down
TimeoutStartSec=0

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable tibia-server.service

print_message "Systemd service created" "$GREEN"

# Setup SSL if domain provided
if [ -n "$DOMAIN_NAME" ]; then
    print_header "Step 9: Installing SSL Certificate"

    apt-get install -y certbot
    certbot certonly --standalone -d $DOMAIN_NAME --non-interactive --agree-tos --email $ADMIN_EMAIL

    print_message "SSL certificate installed" "$GREEN"
fi

# Setup cron for backups
print_header "Step 10: Setting Up Automated Backups"

(crontab -l 2>/dev/null; echo "0 4 * * * $INSTALL_DIR/backup.sh") | crontab -

print_message "Automated backups configured" "$GREEN"

print_header "Installation Complete!"

echo ""
echo -e "${GREEN}################################################################################${NC}"
echo -e "${GREEN}#                      INSTALLATION SUCCESSFUL!                               #${NC}"
echo -e "${GREEN}################################################################################${NC}"
echo ""
echo -e "${YELLOW}Access Points:${NC}"
echo -e "  Game Server:  ${GREEN}$SERVER_NAME (Port 7171)${NC}"
echo -e "  Website:      ${GREEN}http://${DOMAIN_NAME:-YOUR_SERVER_IP}${NC}"
echo -e "  phpMyAdmin:   ${GREEN}http://${DOMAIN_NAME:-YOUR_SERVER_IP}:8080${NC}"
echo ""
echo -e "${YELLOW}Management Commands:${NC}"
echo -e "  Start:    ${GREEN}$INSTALL_DIR/start.sh${NC}"
echo -e "  Stop:     ${GREEN}$INSTALL_DIR/stop.sh${NC}"
echo -e "  Restart:  ${GREEN}$INSTALL_DIR/restart.sh${NC}"
echo -e "  Logs:     ${GREEN}$INSTALL_DIR/logs.sh${NC}"
echo -e "  Backup:   ${GREEN}$INSTALL_DIR/backup.sh${NC}"
echo ""
echo -e "${YELLOW}Docker Commands:${NC}"
echo -e "  Status:   ${GREEN}docker-compose ps${NC}"
echo -e "  Stats:    ${GREEN}docker stats${NC}"
echo ""
echo -e "${YELLOW}Default Credentials:${NC}"
echo -e "  God Account:      ${GREEN}god/god${NC}"
echo -e "  phpMyAdmin root:  ${GREEN}root/$MYSQL_ROOT_PASS${NC}"
echo -e "  phpMyAdmin tibia: ${GREEN}tibia/$MYSQL_TIBIA_PASS${NC}"
echo ""
echo -e "${RED}IMPORTANT:${NC}"
echo "  1. Change the God account password immediately!"
echo "  2. Download the Tibia 8.0 datapack and place in server/data/"
echo "  3. Import the full database schema"
echo ""
echo -e "${GREEN}################################################################################${NC}"