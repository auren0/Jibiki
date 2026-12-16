; Per-user installer (no admin). Build with tool\installer\package_windows.ps1.
#ifndef SourceDir
  #define SourceDir "..\..\dist\Jibiki"
#endif
; Without /DAppVersion, take it from the staged exe ("X.Y.Z+N" -> X.Y.Z).
#ifndef AppVersion
  #define ExeVersion GetStringFileInfo(SourceDir + "\jibiki.exe", "ProductVersion")
  #define AppVersion Copy(ExeVersion, 1, Pos("+", ExeVersion + "+") - 1)
#endif
#pragma message "AppVersion " + AppVersion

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