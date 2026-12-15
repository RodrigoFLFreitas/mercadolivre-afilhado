@echo off
chcp 65001 >nul
title Achadinhos
cd /d "%~dp0"
py -3 --version >nul 2>&1
if not errorlevel 1 (
  py -3 app.py
  goto fim
)
python --version >nul 2>&1
if not errorlevel 1 (
  python app.py
  goto fim
)
echo.
echo  O Python nao esta instalado neste computador.
echo  Baixe em https://www.python.org/downloads/ e marque "Add python.exe to PATH".
echo  Depois, abra este arquivo de novo.
:fim
echo.
pause
