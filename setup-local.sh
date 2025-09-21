#!/bin/bash

################################################################################
# Local Tibia 8.0 Server Setup Script
# Downloads and prepares all components locally before pushing to GitHub
################################################################################

set -e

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

print_header "Tibia 8.0 Server Local Setup"

# Check current directory
if [ ! -f "docker-compose.yml" ]; then
    print_message "Error: Run this script from the tibia-8.0-server directory!" "$RED"
    exit 1
fi

print_header "Step 1: Downloading TFS 1.2 Source"

# Clone TFS source
if [ ! -d "server/tfs-source" ]; then
    git clone https://github.com/otland/forgottenserver.git server/tfs-source
    cd server/tfs-source
    git checkout 1.2
    cd ../..
    print_message "TFS source downloaded" "$GREEN"
else
    print_message "TFS source already exists" "$YELLOW"
fi

print_header "Step 2: Downloading Gesior ACC"

# Clone Gesior ACC
if [ ! -d "website/gesior-files" ]; then
    git clone https://github.com/gesior/Gesior2012.git website/gesior-files
    # Copy files to website root
    cp -r website/gesior-files/* website/
    rm -rf website/gesior-files
    print_message "Gesior ACC downloaded" "$GREEN"
else
    print_message "Gesior ACC already exists" "$YELLOW"
fi

print_header "Step 3: Creating Database Schema"

# Create basic schema
mkdir -p database/schema

cat > database/schema/01-structure.sql << 'SQL'
-- Basic TFS 1.2 Database Structure for Tibia 8.0
CREATE DATABASE IF NOT EXISTS tibia;
USE tibia;

-- Accounts table
CREATE TABLE IF NOT EXISTS `accounts` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(32) NOT NULL,
  `password` char(40) NOT NULL,
  `secret` char(16) DEFAULT NULL,
  `type` int NOT NULL DEFAULT '1',
  `premdays` int NOT NULL DEFAULT '0',
  `lastday` int unsigned NOT NULL DEFAULT '0',
  `email` varchar(255) NOT NULL DEFAULT '',
  `creation` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- Players table
CREATE TABLE IF NOT EXISTS `players` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `group_id` int NOT NULL DEFAULT '1',
  `account_id` int NOT NULL DEFAULT '0',
  `level` int NOT NULL DEFAULT '1',
  `vocation` int NOT NULL DEFAULT '0',
  `health` int NOT NULL DEFAULT '150',
  `healthmax` int NOT NULL DEFAULT '150',
  `experience` bigint NOT NULL DEFAULT '0',
  `lookbody` int NOT NULL DEFAULT '0',
  `lookfeet` int NOT NULL DEFAULT '0',
  `lookhead` int NOT NULL DEFAULT '0',
  `looklegs` int NOT NULL DEFAULT '0',
  `looktype` int NOT NULL DEFAULT '136',
  `lookaddons` int NOT NULL DEFAULT '0',
  `maglevel` int NOT NULL DEFAULT '0',
  `mana` int NOT NULL DEFAULT '0',
  `manamax` int NOT NULL DEFAULT '0',
  `manaspent` int unsigned NOT NULL DEFAULT '0',
  `soul` int unsigned NOT NULL DEFAULT '0',
  `town_id` int NOT NULL DEFAULT '0',
  `posx` int NOT NULL DEFAULT '0',
  `posy` int NOT NULL DEFAULT '0',
  `posz` int NOT NULL DEFAULT '0',
  `conditions` blob,
  `cap` int NOT NULL DEFAULT '0',
  `sex` int NOT NULL DEFAULT '0',
  `lastlogin` bigint unsigned NOT NULL DEFAULT '0',
  `lastip` int unsigned NOT NULL DEFAULT '0',
  `save` tinyint NOT NULL DEFAULT '1',
  `skull` tinyint NOT NULL DEFAULT '0',
  `skulltime` int NOT NULL DEFAULT '0',
  `lastlogout` bigint unsigned NOT NULL DEFAULT '0',
  `blessings` tinyint NOT NULL DEFAULT '0',
  `onlinetime` int NOT NULL DEFAULT '0',
  `deletion` bigint NOT NULL DEFAULT '0',
  `balance` bigint unsigned NOT NULL DEFAULT '0',
  `offlinetraining_time` smallint unsigned NOT NULL DEFAULT '43200',
  `offlinetraining_skill` int NOT NULL DEFAULT '-1',
  `stamina` smallint unsigned NOT NULL DEFAULT '2520',
  `skill_fist` int unsigned NOT NULL DEFAULT '10',
  `skill_fist_tries` bigint unsigned NOT NULL DEFAULT '0',
  `skill_club` int unsigned NOT NULL DEFAULT '10',
  `skill_club_tries` bigint unsigned NOT NULL DEFAULT '0',
  `skill_sword` int unsigned NOT NULL DEFAULT '10',
  `skill_sword_tries` bigint unsigned NOT NULL DEFAULT '0',
  `skill_axe` int unsigned NOT NULL DEFAULT '10',
  `skill_axe_tries` bigint unsigned NOT NULL DEFAULT '0',
  `skill_dist` int unsigned NOT NULL DEFAULT '10',
  `skill_dist_tries` bigint unsigned NOT NULL DEFAULT '0',
  `skill_shielding` int unsigned NOT NULL DEFAULT '10',
  `skill_shielding_tries` bigint unsigned NOT NULL DEFAULT '0',
  `skill_fishing` int unsigned NOT NULL DEFAULT '10',
  `skill_fishing_tries` bigint unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  KEY `account_id` (`account_id`),
  KEY `vocation` (`vocation`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- Add more tables as needed...
SQL

cat > database/schema/02-data.sql << 'SQL'
-- Default data
USE tibia;

-- Create God account
INSERT INTO `accounts` (`name`, `password`, `type`, `premdays`, `email`)
VALUES ('god', SHA1('god'), 5, 65535, 'admin@tibia.com')
ON DUPLICATE KEY UPDATE `name`=`name`;

-- Create God character
INSERT INTO `players` (`name`, `group_id`, `account_id`, `level`, `vocation`, `health`, `healthmax`, `experience`, `looktype`, `town_id`)
VALUES ('God Admin', 6, 1, 2, 0, 150, 150, 100, 75, 1)
ON DUPLICATE KEY UPDATE `name`=`name`;
SQL

print_message "Database schema created" "$GREEN"

print_header "Step 4: Creating Sample Data Structure"

# Create basic data structure for server
mkdir -p server/data/{world,npc,monster,movements,spells,weapons,actions}
mkdir -p server/data/scripts/{actions,creaturescripts,globalevents,movements,talkactions,weapons}

# Create a sample NPC file
cat > server/data/npc/example.xml << 'XML'
<?xml version="1.0" encoding="UTF-8"?>
<npc name="Rook Guard" script="default.lua" walkinterval="2000" floorchange="0">
    <health now="100" max="100"/>
    <look type="134" head="57" body="59" legs="40" feet="76" addons="0"/>
</npc>
XML

print_message "Sample data structure created" "$GREEN"

print_header "Step 5: Creating Docker Test Script"

cat > test-local.sh << 'SCRIPT'
#!/bin/bash

echo "Starting Tibia 8.0 Server locally with Docker..."

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "Error: Docker is not running. Please start Docker Desktop."
    exit 1
fi

# Start services
docker-compose up -d

echo "Waiting for services to start..."
sleep 10

# Show status
docker-compose ps

echo ""
echo "Services are running!"
echo "- Game Server: localhost:7171"
echo "- Website: http://localhost"
echo "- phpMyAdmin: http://localhost:8080"
echo ""
echo "To stop: docker-compose down"
echo "To view logs: docker-compose logs -f [service]"
SCRIPT

chmod +x test-local.sh

print_message "Docker test script created" "$GREEN"

print_header "Step 6: Preparing for GitHub"

# Create GitHub Actions workflow
mkdir -p .github/workflows

cat > .github/workflows/docker-build.yml << 'YAML'
name: Docker Build Test

on:
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]

jobs:
  build:
    runs-on: ubuntu-latest

    steps:
    - uses: actions/checkout@v2

    - name: Build Docker images
      run: docker-compose build

    - name: Test Docker compose
      run: |
        docker-compose up -d
        sleep 30
        docker-compose ps
        docker-compose down
YAML

print_message "GitHub Actions workflow created" "$GREEN"

print_header "Setup Complete!"

echo ""
echo -e "${GREEN}################################################################################${NC}"
echo -e "${GREEN}#                      LOCAL SETUP SUCCESSFUL!                                #${NC}"
echo -e "${GREEN}################################################################################${NC}"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo ""
echo "1. ${BLUE}Download Tibia 8.0 datapack from OTLand:${NC}"
echo "   https://otland.net/threads/8-0-tfs-1-2-server-global-full-real-map.280265/"
echo "   Extract to: server/data/"
echo ""
echo "2. ${BLUE}Test locally with Docker:${NC}"
echo "   ./test-local.sh"
echo ""
echo "3. ${BLUE}Create GitHub repository and push:${NC}"
echo "   git init"
echo "   git add ."
echo "   git commit -m \"Initial Tibia 8.0 server setup\""
echo "   git branch -M main"
echo "   git remote add origin https://github.com/YOUR_USERNAME/tibia-8.0-server.git"
echo "   git push -u origin main"
echo ""
echo "4. ${BLUE}Update VPS install script:${NC}"
echo "   Edit scripts/vps-install.sh"
echo "   Change GITHUB_REPO to your repository"
echo ""
echo "5. ${BLUE}Install on VPS:${NC}"
echo "   Run the vps-install.sh script on your Ubuntu VPS"
echo ""
echo -e "${GREEN}################################################################################${NC}"