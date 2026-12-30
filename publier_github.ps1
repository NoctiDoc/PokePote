# publier_github.ps1 — Déploiement rapide PokéPote vers GitHub Pages
param(
    [string]$Message = "Mise à jour PokéPote"
)

$ErrorActionPreference = "Stop"
Set-Location -Path $PSScriptRoot

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Host "Git n'est pas installé. Télécharge-le sur https://git-scm.com/download/win" -ForegroundColor Red
    Read-Host "Appuie sur Entrée pour fermer"
    exit 1
}

if (Test-Path "cards_brutes") {
    $raw = Get-ChildItem "cards_brutes" -File -ErrorAction SilentlyContinue
    if ($raw -and (Get-Command python -ErrorAction SilentlyContinue)) {
        Write-Host "Optimisation des nouvelles images..." -ForegroundColor Cyan
        python optimiser_images.py
    }
}

if (-not (Test-Path ".git")) {
    Write-Host "Première publication GitHub." -ForegroundColor Yellow
    $repoUrl = Read-Host "Colle l'URL HTTPS de ton dépôt vide GitHub (ex: https://github.com/tonpseudo/pokepote.git)"
    if ([string]::IsNullOrWhiteSpace($repoUrl)) {
        Write-Host "URL vide, opération annulée." -ForegroundColor Red
        exit 1
    }
    git init
    git branch -M main
    git remote add origin $repoUrl
}

git add .
$status = git status --porcelain
if ([string]::IsNullOrWhiteSpace($status)) {
    Write-Host "Aucun changement à publier." -ForegroundColor Green
} else {
    git commit -m $Message
    git push -u origin main
    Write-Host "Publié sur GitHub. GitHub Pages se met à jour en ~30 secondes." -ForegroundColor Green
}

Read-Host "Appuie sur Entrée pour fermer"
