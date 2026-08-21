@echo off
setlocal enabledelayedexpansion
title Configuracao Inicial de PC - JMLink
color 0A

:: ============================================================
::  CONFIGURACAO INICIAL DE PC - PADRONIZACAO
:: ============================================================
::  Rode este .bat a partir da pasta "config-pc" no pendrive,
::  com a pasta "NOTEBOOK" (instaladores) ao lado dele.
::  O script se auto-eleva para Administrador.
:: ============================================================

:: ---------- AUTO-ELEVACAO ----------
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [!] Precisa rodar como Administrador. Reabrindo elevado...
    powershell -NoProfile -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

:: ---------- CONFIGURACOES (ajuste aqui se precisar) ----------
set "PASTA_INSTALADORES=%~dp0NOTEBOOK"
set "USUARIO_LOCAL=ti"
set "SENHA_LOCAL=Oleg@rioM@ciel!#25"
set "DOMINIO=jmlink.corp"

:: CrowdStrike Falcon exige o CID (Customer ID) da sua org para
:: instalar silenciosamente. Preencha abaixo.
set "FALCON_CID=COLE_AQUI_O_CID_DA_SUA_ORG"

set "SERVIDOR_ARQUIVOS=172.19.166.8"

set "COMPUTADOR_ANTIGO=%COMPUTERNAME%"

:: MAC do primeiro adaptador ativo
set "MAC="
for /f "skip=1 tokens=1" %%a in ('wmic nic where "NetEnabled=true" get MACAddress 2^>nul') do (
    if not defined MAC if not "%%a"=="" set "MAC=%%a"
)

echo.
echo ========================================
echo  1. NOME DO COMPUTADOR
echo ========================================
set /p NOVO_NOME="Digite o novo nome do computador: "

echo.
echo ========================================
echo  2. CRIANDO USUARIO LOCAL "%USUARIO_LOCAL%"
echo ========================================
net user %USUARIO_LOCAL% >nul 2>&1
if %errorlevel%==0 (
    echo [i] Usuario ja existe, atualizando senha...
    net user %USUARIO_LOCAL% "%SENHA_LOCAL%" >nul
) else (
    net user %USUARIO_LOCAL% "%SENHA_LOCAL%" /add >nul
)
net localgroup Administradores %USUARIO_LOCAL% /add >nul 2>&1
net localgroup Administrators %USUARIO_LOCAL% /add >nul 2>&1
wmic useraccount where "Name='%USUARIO_LOCAL%'" set PasswordExpires=FALSE >nul 2>&1
set "STATUS_USUARIO=OK"

echo.
echo ========================================
echo  3. INSTALANDO PROGRAMAS
echo ========================================

call :Instalar "Chrome" "ChromeSetup.exe" "/silent /install"
call :Instalar "Falcon" "FalconSensor_Windows.exe" "/install /quiet /norestart CID=%FALCON_CID%"
call :Instalar "FortiClient" "FortiClientVPNOnlineInstaller_7.0.exe" "/quiet /norestart"
call :Instalar "Office" "OfficeSetup.exe" ""
call :Instalar "Lightshot" "setup-lightshot.exe" "/S"
call :Instalar "TeamViewer" "TeamViewer_Host_Setup_x64.exe" "/S"
call :Instalar "WinRAR" "winrar-x64-611br.exe" "/S"

echo.
echo ========================================
echo  4. MAPEANDO UNIDADES DE REDE
echo ========================================
echo Limpando conexoes antigas em P: e S:...
net use P: /delete /y >nul 2>&1
net use S: /delete /y >nul 2>&1

echo Mapeando a pasta Publico para P:...
net use P: \\%SERVIDOR_ARQUIVOS%\publico /persistent:yes
if %errorlevel%==0 (set "ST_UnidadeP=OK") else (set "ST_UnidadeP=FALHOU (codigo %errorlevel%)")

echo Mapeando a pasta Setores para S:...
net use S: \\%SERVIDOR_ARQUIVOS%\setores /persistent:yes
if %errorlevel%==0 (set "ST_UnidadeS=OK") else (set "ST_UnidadeS=FALHOU (codigo %errorlevel%)")

echo.
echo ========================================
echo  5. INGRESSANDO NO DOMINIO E RENOMEANDO
echo ========================================
echo Informe as credenciais de um usuario com permissao para
echo adicionar computadores ao dominio %DOMINIO%.
echo (vai abrir uma janela do Windows pedindo usuario/senha)
echo.

powershell -NoProfile -Command ^
  "$cred = Get-Credential -Message 'Credenciais de dominio (%DOMINIO%)';" ^
  "try {" ^
  "  Add-Computer -DomainName '%DOMINIO%' -NewName '%NOVO_NOME%' -Credential $cred -Force -ErrorAction Stop;" ^
  "  'OK' | Out-File -FilePath '%~dp0domain_join_status.tmp' -Encoding ascii" ^
  "} catch {" ^
  "  $_.Exception.Message | Out-File -FilePath '%~dp0domain_join_status.tmp' -Encoding ascii" ^
  "}"

set "STATUS_DOMINIO=FALHOU"
if exist "%~dp0domain_join_status.tmp" (
    set /p STATUS_DOMINIO=<"%~dp0domain_join_status.tmp"
    del "%~dp0domain_join_status.tmp" >nul 2>&1
)

:: ---------- RELATORIO FINAL ----------
set "RELATORIO=%~dp0relatorio_%NOVO_NOME%.txt"
(
echo ========================================
echo  VERIFICACAO FINAL
echo ========================================
echo Computador ^(antigo^): %COMPUTADOR_ANTIGO%
echo Computador ^(novo^):   %NOVO_NOME%
echo MAC:                 %MAC%
echo Dominio:             %DOMINIO% [%STATUS_DOMINIO%]
echo Usuario:             %USUARIO_LOCAL% [%STATUS_USUARIO%]
echo Senha:               %SENHA_LOCAL%
echo Chrome:              %ST_Chrome%
echo Falcon:              %ST_Falcon%
echo FortiClient:         %ST_FortiClient%
echo Office:              %ST_Office%
echo Lightshot:           %ST_Lightshot%
echo TeamViewer:          %ST_TeamViewer%
echo WinRAR:              %ST_WinRAR%
echo Unidade P: (publico): %ST_UnidadeP%
echo Unidade S: (setores): %ST_UnidadeS%
echo ========================================
) > "%RELATORIO%"

cls
type "%RELATORIO%"
echo.
echo Relatorio salvo em: %RELATORIO%
echo.
echo O computador sera reiniciado em 20 segundos para concluir
echo a renomeacao e o ingresso no dominio.
echo Pressione CTRL+C para cancelar o reinicio.
timeout /t 20
shutdown /r /t 5
exit /b

:Instalar
setlocal
set "NOME=%~1"
set "ARQUIVO=%~2"
set "PARAMS=%~3"
echo Instalando %NOME%...
if not exist "%PASTA_INSTALADORES%\%ARQUIVO%" (
    echo   [X] %NOME%: instalador nao encontrado ^(%ARQUIVO%^)
    endlocal & set "ST_%NOME%=NAO ENCONTRADO"
    goto :eof
)
start /wait "" "%PASTA_INSTALADORES%\%ARQUIVO%" %PARAMS%
if %errorlevel%==0 (
    echo   [OK] %NOME% instalado com sucesso.
    endlocal & set "ST_%NOME%=OK"
) else (
    echo   [X] %NOME% retornou codigo de erro %errorlevel%.
    endlocal & set "ST_%NOME%=FALHOU (codigo %errorlevel%)"
)
goto :eof
