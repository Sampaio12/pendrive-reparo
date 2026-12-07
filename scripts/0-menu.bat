@echo off
REM Menu principal do Kit de Reparo - rode como Administrador
chcp 65001 >nul
title Kit de Reparo - NEXUS
:menu
cls
echo ============================================================
echo   KIT DE REPARO - DIAGNOSTICO E CORRECAO DE PC (Windows)
echo ============================================================
echo   1 - Diagnostico completo (relatorio de tudo)
echo   2 - Tela azul: analisar causa
echo   3 - Rede: IP duplicado, sem internet, DNS, proxy
echo   4 - Sistema: SFC + DISM + CHKDSK
echo   5 - Windows Update travado
echo   6 - Lentidao e limpeza (temporarios, inicializacao, espaco)
echo   7 - Impressora, audio, Loja e relogio
echo   8 - REPARO COMPLETO AUTOMATICO (roda tudo com seguranca)
echo   0 - Sair
echo ============================================================
set /p op=Escolha uma opcao: 
if "%op%"=="1" powershell -ExecutionPolicy Bypass -File "%~dp01-diagnostico-completo.ps1"
if "%op%"=="2" powershell -ExecutionPolicy Bypass -File "%~dp02-tela-azul-analise.ps1"
if "%op%"=="3" powershell -ExecutionPolicy Bypass -File "%~dp03-reparar-rede.ps1"
if "%op%"=="4" call "%~dp04-reparar-sistema.bat"
if "%op%"=="5" powershell -ExecutionPolicy Bypass -File "%~dp05-reparar-windows-update.ps1"
if "%op%"=="6" powershell -ExecutionPolicy Bypass -File "%~dp06-limpeza-e-lentidao.ps1"
if "%op%"=="7" powershell -ExecutionPolicy Bypass -File "%~dp07-impressora-audio-loja.ps1"
if "%op%"=="8" powershell -ExecutionPolicy Bypass -File "%~dp08-reparo-completo.ps1"
if "%op%"=="0" exit
pause
goto menu
