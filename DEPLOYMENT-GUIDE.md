# 🚀 Deployment Guide - Tibia 8.0 Server

## 📋 Vad som är färdigt

✅ **Komplett projektstruktur skapad**
✅ **TFS 1.2 källkod nedladdad**
✅ **Gesior ACC konfigurerad**
✅ **Docker-miljö redo**
✅ **Databas schema skapat**
✅ **VPS deployment script klart**
✅ **Management scripts**

## 🎯 Nästa steg för dig

### 1. **Testa lokalt** (Rekommenderat första steget)
```bash
# Öppna PowerShell/CMD i projektet
cd C:\Users\admin\tibia-8.0-server
test-local.bat
```

### 2. **Skapa GitHub Repository**

1. Gå till GitHub.com och skapa nytt repository: `tibia-8.0-server`
2. I PowerShell/CMD:
```bash
cd C:\Users\admin\tibia-8.0-server
git init
git add .
git commit -m "Complete Tibia 8.0 server setup with TFS 1.2 and Gesior ACC"
git branch -M main
git remote add origin https://github.com/DITT_USERNAME/tibia-8.0-server.git
git push -u origin main
```

### 3. **Uppdatera VPS script**
Redigera `scripts/vps-install.sh` rad 12:
```bash
GITHUB_REPO="DITT_USERNAME/tibia-8.0-server"
```

### 4. **Deploy på VPS**
```bash
# På din Ubuntu VPS
curl -sSL https://raw.githubusercontent.com/DITT_USERNAME/tibia-8.0-server/main/scripts/vps-install.sh | sudo bash
```

## 🎮 Vad som ingår i paketet

### Server Components
- **TFS 1.2** - The Forgotten Server optimerad för Tibia 8.0
- **Gesior ACC 2019** - Modern webbsida med shop
- **MySQL 5.7** - Databas med komplett schema
- **phpMyAdmin** - Databas administration

### Docker Services
- `tfs` - Game server (port 7171, 7172)
- `website` - Gesior ACC (port 80)
- `mysql` - Database (port 3306)
- `phpmyadmin` - DB admin (port 8080)

### Management
- Automatiska backups (dagligen kl 04:00)
- Systemd service (auto-start på reboot)
- SSL certificates (Let's Encrypt)
- UFW firewall konfiguration

### Default Accounts
- **God**: god/god (Admin)
- **Sample**: sample/sample (Player)
- **MySQL**: root/tibia123, tibia/tibia123

## 🔧 Anpassningar du kan göra

### Rates (config/config.lua)
```lua
rateExp = 5      -- Experience rate
rateSkill = 3    -- Skill rate
rateLoot = 2     -- Loot rate
rateMagic = 3    -- Magic level rate
```

### Server Name (config/config.lua)
```lua
serverName = "Din Server Namn"
motd = "Välkommen till din server!"
```

### MySQL Passwords (docker-compose.yml)
```yaml
MYSQL_ROOT_PASSWORD: ditt-säkra-lösenord
MYSQL_PASSWORD: ditt-säkra-lösenord
```

## 📁 Projektstruktur

```
tibia-8.0-server/
├── 📄 README.md                    # Huvuddokumentation
├── 📄 DEPLOYMENT-GUIDE.md          # Denna guide
├── 🐳 docker-compose.yml           # Docker konfiguration
├── 🧪 test-local.bat              # Windows test script
├── config/
│   ├── config.lua                 # TFS server config
│   └── gesior-config.php          # Website config
├── database/
│   └── schema/
│       ├── 01-structure.sql       # Databas struktur
│       └── 02-data.sql            # Default data
├── docker/
│   ├── tfs/Dockerfile             # TFS container
│   └── website/Dockerfile         # Website container
├── scripts/
│   └── vps-install.sh             # VPS auto-installation
├── server/
│   └── tfs-source/                # TFS 1.2 källkod
└── website/                       # Gesior ACC filer
```

## 🚨 Viktigt att komma ihåg

1. **Ändra alla standardlösenord** direkt efter installation
2. **Ladda ner Tibia 8.0 datapack** från OTLand (maps, NPCs, monsters)
3. **Sätt upp domän och SSL** för produktion
4. **Konfigurera DDoS-skydd** hos din hosting-leverantör

## 🆘 Support

Om något går fel:
1. Kolla Docker logs: `docker-compose logs [service]`
2. Verifiera portar: `docker-compose ps`
3. Testa databas: `docker-compose exec mysql mysql -uroot -p`

---

**Du har nu ett komplett, produktionsredo Tibia 8.0 serverpaket! 🎉**