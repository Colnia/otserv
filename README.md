# 🎮 Tibia 8.0 Complete Server Package

Ett komplett Tibia 8.0 serverpaket med TFS 1.2, Gesior ACC, och Docker support. Redo att köra på vilken VPS som helst!

## 🚀 Snabbstart på VPS (Enklaste sättet!)

Kör detta kommando på din Ubuntu 20.04/22.04 VPS:

```bash
curl -sSL https://raw.githubusercontent.com/Colnia/otserv/main/scripts/vps-install.sh | sudo bash
```

Eller ladda ner och kör manuellt:

```bash
wget https://raw.githubusercontent.com/Colnia/otserv/main/scripts/vps-install.sh
chmod +x vps-install.sh
sudo ./vps-install.sh
```

## 📦 Vad ingår?

- **TFS 1.2** - The Forgotten Server optimerad för Tibia 8.0
- **Gesior ACC 2019** - Modern webbsida med shop system
- **MySQL 5.7** - Databas optimerad för gaming
- **phpMyAdmin** - Databas administration
- **Docker Setup** - Kör allt i containers
- **Backup System** - Automatiska dagliga backups
- **Management Scripts** - Enkla kommandon för administration

## 🐳 Lokal utveckling med Docker

### Förutsättningar
- Docker Desktop installerat
- Git
- 4GB RAM minimum

### Installation lokalt

1. **Klona repository:**
```bash
git clone https://github.com/Colnia/otserv.git
cd tibia-8.0-server
```

2. **Starta med Docker Compose:**
```bash
docker-compose up -d
```

3. **Öppna i webbläsare:**
- Spel: `localhost:7171`
- Webbsida: `http://localhost`
- phpMyAdmin: `http://localhost:8080`

## 🛠️ Manuell installation på VPS

Om du vill installera manuellt:

### 1. Klona repository
```bash
cd /home
git clone https://github.com/Colnia/otserv.git tibia-server
cd tibia-server
```

### 2. Installera Docker
```bash
curl -fsSL https://get.docker.com -o get-docker.sh
sh get-docker.sh
```

### 3. Starta servern
```bash
docker-compose up -d
```

## 📁 Projektstruktur

```
tibia-8.0-server/
├── config/               # Konfigurationsfiler
│   ├── config.lua       # TFS server config
│   └── gesior-config.php # Website config
├── database/            # MySQL data och schemas
│   └── schema/          # SQL filer
├── docker/              # Docker konfiguration
│   ├── tfs/            # TFS Docker image
│   └── website/        # Website Docker image
├── scripts/            # Utility scripts
│   └── vps-install.sh  # Automatisk VPS installation
├── server/             # TFS server filer
│   └── data/          # Game data (maps, NPCs, etc)
├── website/           # Gesior ACC filer
└── docker-compose.yml # Docker orchestration
```

## ⚙️ Konfiguration

### Server Rates
Ändra i `config/config.lua`:
```lua
rateExp = 5      -- Experience
rateSkill = 3    -- Skills
rateLoot = 2     -- Loot
rateMagic = 3    -- Magic Level
```

### MySQL Lösenord
Ändra i `docker-compose.yml`:
```yaml
MYSQL_ROOT_PASSWORD: ditt-lösenord
MYSQL_PASSWORD: ditt-lösenord
```

## 🎮 Kommandon

### Docker kommandon
```bash
# Starta server
docker-compose up -d

# Stoppa server
docker-compose down

# Visa status
docker-compose ps

# Visa loggar
docker-compose logs -f tfs

# Starta om en tjänst
docker-compose restart tfs
```

### Management scripts (på VPS)
```bash
./start.sh    # Starta servern
./stop.sh     # Stoppa servern
./restart.sh  # Starta om
./logs.sh     # Visa loggar
./backup.sh   # Kör backup
```

## 📊 Portar

| Port | Tjänst | Beskrivning |
|------|--------|-------------|
| 7171 | Game | Tibia game server |
| 7172 | Login | Tibia login server |
| 80 | Website | Gesior ACC |
| 443 | HTTPS | Säker webbsida |
| 8080 | phpMyAdmin | Databas admin |
| 3306 | MySQL | Databas |

## 🔐 Standard inloggningar

**Ändra dessa direkt efter installation!**

- **God Account:** god/god
- **phpMyAdmin:** root/tibia123
- **MySQL:** tibia/tibia123

## 📝 Viktigt att göra efter installation

1. **Ladda ner Tibia 8.0 datapack**
   - Hämta från OTLand (kräver konto)
   - Placera i `server/data/`

2. **Importera komplett databas schema**
   ```bash
   docker-compose exec mysql mysql -uroot -ptibia123 tibia < /path/to/schema.sql
   ```

3. **Ändra standard lösenord**

4. **Konfigurera domän och SSL**

## 🆘 Felsökning

### Server startar inte
```bash
docker-compose logs tfs
```

### Databas connection fel
```bash
docker-compose exec mysql mysql -uroot -ptibia123 -e "SHOW DATABASES;"
```

### Website visar fel
```bash
docker-compose logs website
```

## 🤝 Bidra

1. Forka projektet
2. Skapa en feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit dina ändringar (`git commit -m 'Add some AmazingFeature'`)
4. Push till branch (`git push origin feature/AmazingFeature`)
5. Öppna en Pull Request

## 📚 Resources

- [OTLand Forum](https://otland.net)
- [TFS Documentation](https://github.com/otland/forgottenserver/wiki)
- [Gesior ACC](https://github.com/gesior)

## 📜 Licens

Detta projekt är baserat på öppen källkod från OTLand communityn.

---

**Notera:** Du behöver ladda ner Tibia 8.0 client och datapack separat från OTLand för full funktionalitet.