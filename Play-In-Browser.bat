@echo off
title PPS Letter Quest - Browser Server
echo Starting PPS Letter Quest on http://localhost:8087 ...
start "" "http://localhost:8087"
python -m http.server 8087 --directory "%~dp0build\web"
