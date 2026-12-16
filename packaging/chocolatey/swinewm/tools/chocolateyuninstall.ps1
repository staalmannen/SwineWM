$ErrorActionPreference = 'Stop'
$packageArgs = @{
  packageName    = 'swinewm'
  softwareName   = 'SwineWM*'
  fileType       = 'msi'
  silentArgs     = '/qn /norestart'
  validExitCodes = @(0, 3010, 1605, 1614, 1641)
}

[array]$key = Get-UninstallRegistryKey -SoftwareName $packageArgs['softwareName']
if ($key.Count -eq 1) {
  $packageArgs['silentArgs'] = "$($key.PSChildName) $($packageArgs['silentArgs'])"
  $packageArgs['file'] = ''
  Uninstall-ChocolateyPackage @packageArgs
} elseif ($key.Count -eq 0) {
  Write-Warning "$packageName has already been uninstalled by other means."
} else {
  Write-Warning "$($key.Count) matches found!"
  Write-Warning 'Contact package maintainer to verify uninstall.'
}
