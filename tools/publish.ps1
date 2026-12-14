# 一键发布：组装 dist → 校验 → 提交 → 推送（推送后 GitHub Actions 自动部署）
#
# 用法：
#   .\tools\publish.ps1                      # 自动生成提交信息
#   .\tools\publish.ps1 "feat: 新增关于页"   # 自定义提交信息

param(
  [string]$Message = ""
)

$ErrorActionPreference = "Stop"
Set-Location (Split-Path -Parent $PSScriptRoot)

Write-Host "==> 组装静态产物" -ForegroundColor Cyan
node tools/build-static.mjs
if ($LASTEXITCODE -ne 0) {
  Write-Host "构建失败，已中止发布" -ForegroundColor Red
  exit 1
}

git add -A
$changes = git status --porcelain
if (-not $changes) {
  Write-Host "没有变更，无需发布" -ForegroundColor Yellow
  exit 0
}

if (-not $Message) {
  $Message = "chore: 更新静态站产物 $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
}

Write-Host "==> 提交：$Message" -ForegroundColor Cyan
git commit -m $Message
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "==> 推送 origin/main" -ForegroundColor Cyan
git push
if ($LASTEXITCODE -ne 0) {
  Write-Host "推送失败" -ForegroundColor Red
  exit $LASTEXITCODE
}

Write-Host "已发布：https://haguo2008.github.io/tailbase-static-site/" -ForegroundColor Green
