; Windows installer of Falemag, compiled with Inno Setup 6 by
; .github/workflows/release.yml. See Docs/build.md, "Windows release".
;
; ISCC /DAppVersion=0.1.0 /DVietnameseMessages=C:\path\Vietnamese.isl falemag.iss
; packs build\windows into build\installer.

#ifndef AppVersion
  #error Pass the version with /DAppVersion=x.y.z
#endif
#ifndef VietnameseMessages
  #error Pass the Vietnamese messages with /DVietnameseMessages=<file>
#endif

[Setup]
; Never change AppId: Windows uses it to find the version to upgrade.
AppId={{64F2B65C-5A9C-4F0B-9D35-7C1C0E9A2B17}
AppName=Falemag
AppVersion={#AppVersion}
AppVerName=Falemag {#AppVersion}
AppPublisher=Falemag
AppPublisherURL=https://github.com/nhatphucpham/fal-gaming
VersionInfoVersion={#AppVersion}
; Installs for the current user, so Windows asks for no administrator rights.
PrivilegesRequired=lowest
DefaultDirName={autopf}\Falemag
DisableProgramGroupPage=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
CloseApplications=yes
SetupIconFile=falemag.ico
UninstallDisplayIcon={app}\Falemag.exe
WizardStyle=modern
Compression=lzma2/max
SolidCompression=yes
OutputDir=..\..\build\installer
OutputBaseFilename=Falemag-Setup-{#AppVersion}

[Languages]
Name: "vi"; MessagesFile: "{#VietnameseMessages}"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"

[InstallDelete]
; Files a newer version no longer ships must not stay behind an upgrade.
Type: files; Name: "{app}\*.dll"
Type: files; Name: "{app}\*.pck"

[Files]
Source: "..\..\build\windows\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs

[Icons]
Name: "{autoprograms}\Falemag"; Filename: "{app}\Falemag.exe"
Name: "{autodesktop}\Falemag"; Filename: "{app}\Falemag.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\Falemag.exe"; Description: "{cm:LaunchProgram,Falemag}"; Flags: nowait postinstall skipifsilent
; An update from within the app (Systems/App/app_updater.gd) opens it again.
Filename: "{app}\Falemag.exe"; Flags: nowait; Check: IsRelaunchWanted

[Code]
function IsRelaunchWanted: Boolean;
begin
  Result := ExpandConstant('{param:relaunch|0}') = '1';
end;
