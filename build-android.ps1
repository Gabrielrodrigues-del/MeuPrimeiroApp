<# 
.SYNOPSIS
Script para build automatizado do app no EAS (Expo Application Services)

.DESCRIPTION
Executa login, build preview e/ou development client para Android.
Requer: Node.js, npm, conta Expo (expo.dev)

.NOTES
Execute no PowerShell como Administrador se der erro de permissão.
#>

param(
    [ValidateSet('preview', 'development', 'production', 'all')]
    [string]$Profile = 'preview'
)

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "  BUILD ANDROID - Meu Contador de Metas  " -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# Verifica se está no diretório correto
$projectDir = "D:\AULA MOBILE\AppRk\contadormobile"
if (-not (Test-Path "$projectDir\package.json")) {
    Write-Error "Diretório do projeto não encontrado: $projectDir"
    exit 1
}
Set-Location $projectDir
Write-Host "Diretório: $(Get-Location)" -ForegroundColor Gray

# 1. Verifica/instala EAS CLI
Write-Host "`n[1/5] Verificando EAS CLI..." -ForegroundColor Yellow
try {
    $easVersion = eas --version 2>$null
    Write-Host "  EAS CLI já instalado: $easVersion" -ForegroundColor Green
} catch {
    Write-Host "  Instalando EAS CLI..." -ForegroundColor Yellow
    npm install -g eas-cli
    if ($LASTEXITCODE -ne 0) {
        Write-Error "Falha ao instalar EAS CLI"
        exit 1
    }
}

# 2. Verifica login
Write-Host "`n[2/5] Verificando autenticação Expo..." -ForegroundColor Yellow
$user = eas whoami 2>$null
if (-not $user) {
    Write-Host "  Não logado. Iniciando login..." -ForegroundColor Yellow
    eas login
    if ($LASTEXITCODE -ne 0) {
        Write-Error "Login falhou. Verifique suas credenciais."
        exit 1
    }
    $user = eas whoami
}
Write-Host "  Logado como: $user" -ForegroundColor Green

# 3. Verifica configuração do projeto
Write-Host "`n[3/5] Verificando configuração..." -ForegroundColor Yellow
if (-not (Test-Path "eas.json")) {
    Write-Host "  Criando eas.json..." -ForegroundColor Yellow
    @"
{
  "cli": { "version": ">= 5.0.0", "appVersionSource": "remote" },
  "build": {
    "development": { "developmentClient": true, "distribution": "internal" },
    "preview": { "distribution": "internal", "android": { "buildType": "apk" } },
    "production": { "autoIncrement": true }
  },
  "submit": { "production": {} }
}
"@ | Out-File -Encoding UTF8 eas.json
}
Write-Host "  eas.json OK" -ForegroundColor Green

# 4. Executa build
$profiles = @()
switch ($Profile) {
    'preview'       { $profiles = @('preview') }
    'development'   { $profiles = @('development') }
    'production'    { $profiles = @('production') }
    'all'           { $profiles = @('development', 'preview', 'production') }
}

foreach ($p in $profiles) {
    Write-Host "`n[4/5] Iniciando build --profile $p ..." -ForegroundColor Yellow
    Write-Host "  Isso pode levar 10-20 minutos. Acompanhe no terminal ou em expo.dev" -ForegroundColor Gray
    
    $cmd = "eas build --platform android --profile $p --non-interactive"
    Write-Host "  Comando: $cmd" -ForegroundColor Gray
    
    # Executa e mostra saída em tempo real
    $process = Start-Process eas -ArgumentList "build", "--platform", "android", "--profile", $p, "--non-interactive" -Wait -PassThru -NoNewWindow
    
    if ($process.ExitCode -eq 0) {
        Write-Host "`n  ✅ Build $p concluído com sucesso!" -ForegroundColor Green
    } else {
        Write-Error "`n  ❌ Build $p falhou (código: $($process.ExitCode))"
        if ($Profile -ne 'all') { exit 1 }
    }
}

# 5. Resumo
Write-Host "`n[5/5] Resumo" -ForegroundColor Yellow
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Build(s) finalizado(s)." -ForegroundColor Green
Write-Host ""
Write-Host "Próximos passos:" -ForegroundColor Cyan
Write-Host "  1. Acesse https://expo.dev/accounts/$user/projects/meu-contador-de-metas/builds" -ForegroundColor Gray
Write-Host "  2. Baixe o .apk do build desejado" -ForegroundColor Gray
Write-Host "  3. Instale no Android (permita 'fontes desconhecidas')" -ForegroundColor Gray
Write-Host ""
if ($profiles -contains 'development') {
    Write-Host "Para development build:" -ForegroundColor Cyan
    Write-Host "  npx expo start --dev-client" -ForegroundColor Gray
    Write-Host "  Escaneie o QR Code com o app instalado (não o Expo Go)" -ForegroundColor Gray
}
Write-Host "==========================================" -ForegroundColor Cyan