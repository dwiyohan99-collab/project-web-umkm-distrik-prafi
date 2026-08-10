@echo off
cd /d %~dp0
echo PERINGATAN: semua data MySQL dalam project ini akan dihapus.
pause
docker compose down -v
docker compose up --build
pause
