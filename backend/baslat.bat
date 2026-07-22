@echo off
echo Eski Java sunuculari ve portlar temizleniyor...
powershell -Command "Get-NetTCPConnection -LocalPort 8080 -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess | Stop-Process -Force" 2>nul

echo PostgreSQL servisi uyandiriliyor...
powershell -Command "Get-Service -Name '*postgres*' | Start-Service -PassThru" 2>nul

echo Spring Boot sunucusu baslatiliyor...
call .\mvnw.cmd spring-boot:run
pause