; Inno Setup script for UpgradeAll Windows installer (.exe)
; Invoked by tools/package-windows.ps1 with /DAppVersion, /DArch, /DBundleDir,
; /DOutputDir, /DOutputBaseFilename, /DArchAllowed, and /DArchInstallMode.
;
; Per-user install only: never asks for administrator rights and never offers
; an all-users install. Files go to %LOCALAPPDATA%\Programs\UpgradeAll, the
; uninstall entry is written under HKCU, and shortcuts go to the user's own
; Start Menu (and desktop, optionally).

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

#define UninstallKey "Software\Microsoft\Windows\CurrentVersion\Uninstall\{8E9A74B0-2D6F-4D5A-9C3E-7A4B1F2E6D8C}_is1"

[Setup]
AppId={{8E9A74B0-2D6F-4D5A-9C3E-7A4B1F2E6D8C}
AppName=UpgradeAll
AppVersion={#AppVersion}
AppPublisher=DUpdateSystem
AppPublisherURL=https://github.com/DUpdateSystem/UpgradeAll
AppSupportURL=https://github.com/DUpdateSystem/UpgradeAll/issues
AppUpdatesURL=https://github.com/DUpdateSystem/UpgradeAll/releases
DefaultDirName={localappdata}\Programs\UpgradeAll
DefaultGroupName=UpgradeAll
AllowNoIcons=yes
LicenseFile=..\LICENSE
OutputDir={#OutputDir}
OutputBaseFilename={#OutputBaseFilename}
SetupIconFile=..\app_flutter\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\upgradeall.exe
PrivilegesRequired=lowest
; Keep per-user mode even when an older install recorded other privileges.
UsePreviousPrivileges=no
ArchitecturesAllowed={#ArchAllowed}
ArchitecturesInstallIn64BitMode={#ArchInstallMode}
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
DisableProgramGroupPage=yes
; Close a running UpgradeAll (Restart Manager) so updates can replace its
; files, and start it again afterwards when it was closed this way.
CloseApplications=yes
RestartApplications=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "{#BundleDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{userprograms}\UpgradeAll"; Filename: "{app}\upgradeall.exe"
Name: "{userdesktop}\UpgradeAll"; Filename: "{app}\upgradeall.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\upgradeall.exe"; Description: "{cm:LaunchProgram,UpgradeAll}"; Flags: nowait postinstall skipifsilent
; Silent self-update passes /RELAUNCH=1: start the updated app unless Restart
; Manager already restarted it.
Filename: "{app}\upgradeall.exe"; Flags: nowait; Check: ShouldRelaunchAfterSilentUpdate

[UninstallDelete]
; Only when the uninstaller is started with /DELETEUSERDATA=1 (the in-app
; uninstall dialog offers this as an opt-in checkbox).
Type: filesandordirs; Name: "{userappdata}\net.xzos.upgradeall"; Check: DeleteUserData
Type: filesandordirs; Name: "{localappdata}\net.xzos.upgradeall"; Check: DeleteUserData

[Code]
function HasCommandLineSwitch(const Name: String): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 1 to ParamCount do
  begin
    if CompareText(ParamStr(I), Name) = 0 then
    begin
      Result := True;
      Exit;
    end;
  end;
end;

function ShouldRelaunchAfterSilentUpdate: Boolean;
begin
  Result := WizardSilent and HasCommandLineSwitch('/RELAUNCH=1');
end;

function DeleteUserData: Boolean;
begin
  Result := HasCommandLineSwitch('/DELETEUSERDATA=1');
end;

function InitializeSetup: Boolean;
var
  MachineDir: String;
begin
  Result := True;
  { An older all-users install lives in Program Files and is registered in
    HKLM. Updating it would need administrator rights, so refuse instead of
    creating a second per-user copy. }
  if RegQueryStringValue(HKLM, '{#UninstallKey}', 'InstallLocation', MachineDir) then
  begin
    if not WizardSilent then
      MsgBox('UpgradeAll is installed for all users in ' + MachineDir + '.' + #13#10 +
        'Uninstall that copy first (administrator rights required), then run this installer again to install UpgradeAll for your user account.',
        mbError, MB_OK);
    Result := False;
  end;
end;
