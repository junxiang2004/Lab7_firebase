@echo off
cd /d "%~dp0"
call flutter run -d chrome --web-port 7357 --dart-define-from-file=firebase_config.json
pause
