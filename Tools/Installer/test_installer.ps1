# Installs a built Falemag-Setup-*.exe silently, starts the installed app,
# upgrades over it, once closed and once while it is open, and uninstalls it.
# Fails when any step fails. CI runs it on a clean Windows machine; on your own
# machine it would remove an installed Falemag (never the scripts, settings
# and films).
param(
	[Parameter(Mandatory)] [string] $Setup,
	[Parameter(Mandatory)] [string] $Version,
	[string] $Screenshot = ""
)
$ErrorActionPreference = "Stop"

function Invoke-Checked([string] $File, [string[]] $Arguments, [int] $TimeoutSec) {
	$process = Start-Process -FilePath $File -ArgumentList $Arguments -PassThru
	# Reading Handle keeps ExitCode available after the process ends.
	$null = $process.Handle
	if (-not $process.WaitForExit($TimeoutSec * 1000)) {
		$process.Kill()
		throw "Installer: $File did not end within $TimeoutSec s"
	}
	if ($process.ExitCode -ne 0) { throw "Installer: $File exited with $($process.ExitCode)" }
}

$app = Join-Path $env:LOCALAPPDATA "Programs\Falemag"
$exe = Join-Path $app "Falemag.exe"
$shortcut = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\Falemag.lnk"
$silent = "/VERYSILENT", "/SUPPRESSMSGBOXES", "/NORESTART", "/CURRENTUSER"

Invoke-Checked $Setup $silent 300
foreach ($file in $exe, (Join-Path $app "Falemag.pck"), $shortcut) {
	if (-not (Test-Path $file)) { throw "Installer: $file is missing after the install" }
}
$stamped = (Get-Item $exe).VersionInfo.ProductVersion
if (-not $stamped.StartsWith($Version)) { throw "Installer: Falemag.exe says version '$stamped', not $Version" }

$log = Join-Path $env:TEMP "falemag_start.log"
Invoke-Checked $exe @("--headless", "--log-file", "`"$log`"", "--quit-after", "120") 120
Get-Content $log
if (Select-String -Path $log -Pattern "ERROR:" -CaseSensitive) { throw "Installer: the installed app logged errors" }

if ($Screenshot) {
	# For a person to look at; this machine has no GPU, so it proves nothing.
	$process = Start-Process -FilePath $exe -PassThru
	Start-Sleep -Seconds 40
	if ($process.HasExited) { throw "Installer: the app closed by itself with $($process.ExitCode)" }
	Add-Type -AssemblyName System.Windows.Forms, System.Drawing
	$bounds = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
	$bitmap = New-Object System.Drawing.Bitmap $bounds.Width, $bounds.Height
	[System.Drawing.Graphics]::FromImage($bitmap).CopyFromScreen($bounds.Location, [System.Drawing.Point]::Empty, $bounds.Size)
	$bitmap.Save($Screenshot)
	$process.Kill()
	$process.WaitForExit()
}

# What the user took into the app must outlive every update (and the uninstall).
$data = Join-Path $env:APPDATA "Godot\app_userdata\Falemag"
$own = @{ "props\installer_test.falasset" = "a prop"; "sounds\music\installer test.mp3" = "a song" }
foreach ($file in $own.Keys) {
	New-Item -ItemType Directory -Force (Split-Path (Join-Path $data $file)) | Out-Null
	Set-Content -Path (Join-Path $data $file) -Value $own[$file]
}
function Assert-OwnFiles([string] $When) {
	foreach ($file in $own.Keys) {
		$path = Join-Path $data $file
		if (-not (Test-Path $path) -or (Get-Content $path) -ne $own[$file]) { throw "Installer: the user's $file is lost or changed after $When" }
	}
}

Invoke-Checked $Setup $silent 300
if (-not (Test-Path $exe)) { throw "Installer: Falemag.exe is missing after the upgrade" }
Assert-OwnFiles "the upgrade"

# As AppUpdater.install() does, but with the app still open: it must be closed,
# replaced and opened again.
$old = Start-Process -FilePath $exe -PassThru
$null = $old.Handle
Start-Sleep -Seconds 10
if ($old.HasExited) { throw "Installer: the app closed by itself before the update" }
Invoke-Checked $Setup @("/SILENT", "/NORESTART", "/relaunch=1") 300
if (-not $old.WaitForExit(10000)) { throw "Installer: the old app is still open after the update" }
$new = $null
for ($i = 0; $i -lt 20 -and -not $new; $i++) {
	Start-Sleep -Seconds 1
	$new = Get-Process -Name Falemag -ErrorAction SilentlyContinue
}
if (-not $new) { throw "Installer: the app was not opened again after the update" }
$new | Stop-Process -Force
$new | Wait-Process -Timeout 30 -ErrorAction SilentlyContinue
Assert-OwnFiles "the update from within the app"

Invoke-Checked (Join-Path $app "unins000.exe") @("/VERYSILENT", "/SUPPRESSMSGBOXES", "/NORESTART") 120
# The uninstaller ends just before its copy in %TEMP% has removed the folder.
for ($i = 0; $i -lt 20 -and (Test-Path $app); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path $app) { throw "Installer: $app is still there after the uninstall" }
if (Test-Path $shortcut) { throw "Installer: the Start menu shortcut is still there after the uninstall" }
Assert-OwnFiles "the uninstall"
foreach ($file in $own.Keys) { Remove-Item (Join-Path $data $file) }
Write-Output "Installer: install, start, upgrade and uninstall passed"
