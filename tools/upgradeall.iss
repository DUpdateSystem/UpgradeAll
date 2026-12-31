; Inno Setup script for UpgradeAll Windows installer (.exe)
; Invoked by tools/package-windows.ps1 with /DAppVersion, /DArch, /DBundleDir,
; /DOutputDir, /DOutputBaseFilename, /DArchAllowed, and /DArchInstallMode.

#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef Arch
  #define Arch "x86_64"
#endif
#ifndef ArchAllowed
  #define ArchAllowed "x64compatible"
#endif
#ifndef ArchInstallMode
  #define ArchInstallMode "x64compatible"
#endif
#ifndef OutputBaseFilename
  #define OutputBaseFilename "UpgradeAll-windows-" + Arch
#endif

[Setup]
AppId={{8E9A74B0-2D6F-4D5A-9C3E-7A4B1F2E6D8C}
AppName=UpgradeAll
AppVersion={#AppVersion}
AppPublisher=DUpdateSystem
AppPublisherURL=https://github.com/DUpdateSystem/UpgradeAll
AppSupportURL=https://github.com/DUpdateSystem/UpgradeAll/issues
AppUpdatesURL=https://github.com/DUpdateSystem/UpgradeAll/releases
DefaultDirName={autopf}\UpgradeAll
DefaultGroupName=UpgradeAll
AllowNoIcons=yes
LicenseFile=..\LICENSE
OutputDir={#OutputDir}
OutputBaseFilename={#OutputBaseFilename}
SetupIconFile=..\app_flutter\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\upgradeall.exe
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed={#ArchAllowed}
ArchitecturesInstallIn64BitMode={#ArchInstallMode}
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
DisableProgramGroupPage=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "{#BundleDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\UpgradeAll"; Filename: "{app}\upgradeall.exe"
Name: "{autodesktop}\UpgradeAll"; Filename: "{app}\upgradeall.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\upgradeall.exe"; Description: "{cm:LaunchProgram,UpgradeAll}"; Flags: nowait postinstall skipifsilent
