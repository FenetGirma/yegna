# Builds the website (build\web) from scratch and checks nothing is missing.
#
# Use this instead of a plain `flutter build web`: a quick rebuild sometimes
# leaves out files that didn't change (every picture, the icon font, the
# app icons), and the site then shows blank pictures and icons.
#
#   powershell -ExecutionPolicy Bypass -File tool\build_web.ps1
#
# Then drag the build\web FOLDER itself (not the files inside it) onto
# Netlify (Site → Deploys).

$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)

flutter clean | Out-Null
flutter build web --release
if ($LASTEXITCODE -ne 0) { throw 'flutter build web failed' }

$web = 'build\web'
$checks = @(
  @{ Name = 'pictures';   Built = "$web\assets\assets\images"; Source = 'assets\images' },
  @{ Name = 'recordings'; Built = "$web\assets\assets\audio";  Source = 'assets\audio' },
  @{ Name = 'app icons';  Built = "$web\icons";                Source = 'web\icons' }
)
$ok = $true
foreach ($c in $checks) {
  $built = (Get-ChildItem $c.Built -Recurse -File -ErrorAction SilentlyContinue).Count
  $source = (Get-ChildItem $c.Source -Recurse -File).Count
  $mark = if ($built -eq $source) { 'ok ' } else { $ok = $false; 'MISSING' }
  "{0} {1}: {2} of {3}" -f $mark, $c.Name, $built, $source
}
foreach ($f in @("$web\assets\fonts\MaterialIcons-Regular.otf", "$web\favicon.png", "$web\manifest.json", "$web\index.html")) {
  if (Test-Path $f) { "ok  $f" } else { $ok = $false; "MISSING $f" }
}
if (-not $ok) { throw 'The build is incomplete. Run this script again.' }
"Ready: drag the build\web folder onto Netlify."
