@echo off
echo Starting Tibia 8.0 Server locally with Docker...
echo.

rem Check if Docker is running
docker info >nul 2>&1
if errorlevel 1 (
    echo ERROR: Docker is not running. Please start Docker Desktop.
    pause
    exit /b 1
)

echo Docker is running. Starting services...
docker-compose up -d

echo.
echo Waiting for services to start...
timeout /t 10 /nobreak >nul

echo.
echo Checking service status...
docker-compose ps

echo.
echo Services are running!
echo - Game Server: localhost:7171
echo - Website: http://localhost
echo - phpMyAdmin: http://localhost:8080
echo.
echo Login credentials:
echo - God account: god/god
echo - Sample account: sample/sample
echo - phpMyAdmin: root/tibia123
echo.
echo To stop: docker-compose down
echo To view logs: docker-compose logs -f [service]
echo.
pause