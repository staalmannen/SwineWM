$ErrorActionPreference = 'Stop'

$packageName = 'swinewm'
# Tokens filled by CI for each release:
$url        = '{{URL}}'
$checksum   = '{{CHECKSUM}}'

$packageArgs = @{
  packageName    = $packageName
  fileType       = 'msi'
  url64bit       = $url
  checksum64     = $checksum
  checksumType64 = 'sha256'
  silentArgs     = '/qn /norestart'
  validExitCodes = @(0, 3010, 1641)
}

Install-ChocolateyPackage @packageArgs
