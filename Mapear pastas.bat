@echo off
chcp 65001 >nul
title Menu TI - Mapeamento de Rede e Instalação de Softwares
color 0A

:MENU
cls
echo =======================================================
echo                MENU DE OPCOES - TI
echo =======================================================
echo.
echo  1 - Mapeamento de rede
echo  2 - Instalacao de programas
echo  3 - Outros
echo  0 - Sair
echo.
echo =======================================================
set /p opcao="Escolha uma opcao: "

if "%opcao%"=="1" goto MAPEAMENTO
if "%opcao%"=="2" goto INSTALACAO
if "%opcao%"=="3" goto OUTROS
if "%opcao%"=="0" goto SAIR

echo.
echo Opcao invalida! Tente novamente.
pause
goto MENU

:: =======================================================
:: 1. MAPEAMENTO DE REDE
:: =======================================================
:MAPEAMENTO
cls
echo =======================================================
echo 1. MAPEANDO UNIDADES DE REDE
echo =======================================================
echo Limpando conexoes antigas em P: e S:...
net use P: /delete /y >nul 2>&1
net use S: /delete /y >nul 2>&1
echo Mapeando a pasta Publico para P:...
net use P: \\172.19.166.8\publico /persistent:yes
echo Mapeando a pasta Setores para S:...
net use S: \\172.19.166.8\setores /persistent:yes
echo.
echo =======================================================
echo Mapeamento concluido com sucesso!
echo =======================================================
pause
goto MENU

:: =======================================================
:: 2. INSTALACAO DE PROGRAMAS
:: =======================================================
:INSTALACAO
cls
echo =======================================================
echo 2. INICIANDO A INSTALACAO DOS SOFTWARES
echo =======================================================
set "INSTALL_DIR=S:\TI\34 - Softwares\SOFTWARE DE INSTALACOES\NOTEBOOKE"
if not exist "%INSTALL_DIR%" (
    echo [ERRO] O diretorio de instalacao nao foi encontrado:
    echo "%INSTALL_DIR%"
    echo Verifique se o mapeamento de rede foi feito antes ^(opcao 1^) e tente novamente.
    pause
    goto MENU
)
echo [1/7] Instalando Google Chrome...
start /wait "" "%INSTALL_DIR%\ChromeSetup.exe"
echo [2/7] Instalando Falcon Sensor...
start /wait "" "%INSTALL_DIR%\FalconSensor_Windows.exe"
echo [3/7] Instalando FortiClient VPN...
start /wait "" "%INSTALL_DIR%\FortiClientVPNOnlineInstaller_7.0.exe"
echo [4/7] Instalando Microsoft Office...
start /wait "" "%INSTALL_DIR%\OfficeSetup.exe"
echo [5/7] Instalando Lightshot...
start /wait "" "%INSTALL_DIR%\setup-lightshot.exe"
echo [6/7] Instalando TeamViewer...
start /wait "" "%INSTALL_DIR%\TeamViewer_Host_Setup_x64.exe"
echo [7/7] Instalando WinRAR...
start /wait "" "%INSTALL_DIR%\winrar-x64-611br.exe"
echo.
echo =======================================================
echo Instalacoes concluidas com sucesso!
echo =======================================================
pause
goto MENU

:: =======================================================
:: 3. OUTROS
:: =======================================================
:OUTROS
cls
echo =======================================================
echo 3. OUTRAS OPCOES
echo =======================================================
echo.
echo  Nenhuma acao configurada nesta secao ainda.
echo  Adicione aqui novos comandos ou submenus conforme necessario.
echo.
pause
goto MENU

:SAIR
cls
echo Encerrando...
timeout /t 1 >nul
exit /b