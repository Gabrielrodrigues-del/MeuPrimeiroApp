@echo off
chcp 65001 >nul
title Build Android - Meu Contador de Metas

echo ==========================================
echo   BUILD ANDROID - Meu Contador de Metas
echo ==========================================
echo.

REM Verifica se está no diretório correto
if not exist "package.json" (
    echo ERRO: Execute este script na pasta do projeto (contadormobile)
    pause
    exit /b 1
)

echo [1/4] Verificando EAS CLI...
eas --version >nul 2>&1
if errorlevel 1 (
    echo Instalando EAS CLI...
    npm install -g eas-cli
    if errorlevel 1 (
        echo ERRO: Falha ao instalar EAS CLI
        pause
        exit /b 1
    )
) else (
    echo EAS CLI OK
)

echo.
echo [2/4] Verificando login Expo...
eas whoami >nul 2>&1
if errorlevel 1 (
    echo Nao logado. Iniciando login...
    eas login
    if errorlevel 1 (
        echo ERRO: Login falhou
        pause
        exit /b 1
    )
) else (
    for /f "delims=" %%u in ('eas whoami') do set EXPO_USER=%%u
    echo Logado como: %EXPO_USER%
)

echo.
echo [3/4] Verificando eas.json...
if not exist "eas.json" (
    echo Criando eas.json...
    echo { > eas.json
    echo   "cli": { "version": ">= 5.0.0", "appVersionSource": "remote" }, >> eas.json
    echo   "build": { >> eas.json
    echo     "development": { "developmentClient": true, "distribution": "internal" }, >> eas.json
    echo     "preview": { "distribution": "internal", "android": { "buildType": "apk" } }, >> eas.json
    echo     "production": { "autoIncrement": true } >> eas.json
    echo   }, >> eas.json
    echo   "submit": { "production": {} } >> eas.json
    echo } >> eas.json
)
echo eas.json OK

echo.
echo [4/4] Iniciando build preview (APK instalavel)...
echo Isso pode levar 10-20 minutos. Acompanhe no terminal ou em expo.dev
echo.

eas build --platform android --profile preview --non-interactive

if errorlevel 1 (
    echo.
    echo ERRO: Build falhou. Verifique o log acima.
    pause
    exit /b 1
)

echo.
echo ==========================================
echo BUILD CONCLUIDO COM SUCESSO!
echo ==========================================
echo.
echo Proximos passos:
echo 1. Acesse https://expo.dev/accounts/%EXPO_USER%/projects/meu-contador-de-metas/builds
echo 2. Baixe o .apk do build
echo 3. Instale no Android (permita "fontes desconhecidas")
echo.
echo Para development build (com SQLite + Expo Go customizado):
echo   eas build --platform android --profile development
echo   npx expo start --dev-client
echo ==========================================
pause