; Per-user installer (no admin). Build with tool\installer\package_windows.ps1.
#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef SourceDir
  #define SourceDir "..\..\dist\Jibiki"
#endif

[Setup]
; Never change AppId: upgrades and uninstall depend on it.
AppId={{6F1C9B52-3A7E-4D0B-9C41-8E2A5D7F1B36}
AppName=Jibiki
AppVersion={#AppVersion}
AppPublisher=Jibiki
DefaultDirName={autopf}\Jibiki
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\..\dist
OutputBaseFilename=jibiki-{#AppVersion}-setup
SetupIconFile=..\..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\jibiki.exe
Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[InstallDelete]
; Stale assets from an older version.
Type: filesandordirs; Name: "{app}\data"

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion

[Icons]
Name: "{autoprograms}\Jibiki"; Filename: "{app}\jibiki.exe"
Name: "{autodesktop}\Jibiki"; Filename: "{app}\jibiki.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\jibiki.exe"; Description: "{cm:LaunchProgram,Jibiki}"; Flags: nowait postinstall skipifsilent

; User data in %APPDATA%\Jibiki is intentionally kept on uninstall.