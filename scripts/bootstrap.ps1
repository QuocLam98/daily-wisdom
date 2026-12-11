# Sinh phần khung nền tảng (gradle, Xcode project...) cho mã nguồn đã có.
# `flutter create` KHÔNG ghi đè file đã tồn tại (lib/, AndroidManifest.xml, widget native...).
#   powershell -ExecutionPolicy Bypass -File scripts/bootstrap.ps1
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    Write-Error 'Chưa cài Flutter SDK. Xem https://docs.flutter.dev/get-started/install/windows'
}

flutter create --org vn.dailywisdom --project-name daily_wisdom --platforms android,ios .

# Bỏ test mẫu của template (tham chiếu MyApp không tồn tại).
$sample = 'test/widget_test.dart'
if ((Test-Path $sample) -and (Select-String -Path $sample -Pattern 'MyApp' -Quiet)) { Remove-Item $sample }

flutter pub get
flutter test

Write-Host ''
Write-Host 'Xong phần tự động. Các bước thủ công còn lại: docs/DEVELOPMENT.md mục "Thiết lập lần đầu".'
