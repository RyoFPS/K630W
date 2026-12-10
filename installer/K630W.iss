#ifndef AppVersion
  #define AppVersion "0.1.0"
#endif

[Setup]
AppId={{852C7781-EDEB-47A9-85CB-2921C2FEC5CD}
AppName=K630W Remap
AppVersion={#AppVersion}
AppPublisher=RyoFPS
AppPublisherURL=https://github.com/RyoFPS/K630W
AppSupportURL=https://github.com/RyoFPS/K630W/issues
AppUpdatesURL=https://github.com/RyoFPS/K630W/releases
DefaultDirName={localappdata}\Programs\K630W Remap
DefaultGroupName=K630W Remap
PrivilegesRequired=lowest
ArchitecturesAllowed=x64os
ArchitecturesInstallIn64BitMode=x64os
MinVersion=10.0
UninstallDisplayIcon={app}\K630W Remap.exe
OutputDir=..\release
OutputBaseFilename=K630W-Remap-Setup-{#AppVersion}-x64
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
DisableProgramGroupPage=yes
CloseApplications=yes
RestartApplications=no
SetupLogging=yes

[Tasks]
Name: "desktopicon"; Description: "Buat shortcut di desktop"; Flags: unchecked
Name: "driver"; Description: "Pasang driver Interception (memerlukan izin administrator dan restart Windows)"; Check: DriverMissing

[Files]
Source: "..\dist\K630W Remap.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\dist\README.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\dist\Install Driver.cmd"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\dist\Uninstall Driver.cmd"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\dist\Pilih Keyboard.cmd"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\dist\driver\Manage-Driver.ps1"; DestDir: "{app}\driver"; Flags: ignoreversion
Source: "..\dist\driver\install-interception.exe"; DestDir: "{app}\driver"; Flags: ignoreversion
Source: "..\dist\driver\install-interception.exe"; Flags: dontcopy
Source: "..\src\Lib\AutoHotInterception.dll"; DestDir: "{app}\Lib"; Flags: ignoreversion
Source: "..\src\Lib\x64\interception.dll"; DestDir: "{app}\Lib\x64"; Flags: ignoreversion
Source: "..\dist\licenses\*"; DestDir: "{app}\licenses"; Flags: ignoreversion

[Icons]
Name: "{group}\K630W Remap"; Filename: "{app}\K630W Remap.exe"; WorkingDir: "{app}"
Name: "{group}\Pilih Keyboard"; Filename: "{app}\Pilih Keyboard.cmd"; WorkingDir: "{app}"
Name: "{autodesktop}\K630W Remap"; Filename: "{app}\K630W Remap.exe"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "{app}\K630W Remap.exe"; WorkingDir: "{app}"; Description: "Jalankan K630W Remap"; Flags: nowait postinstall skipifsilent unchecked

[Code]
var
  DriverInstalled: Boolean;

function DriverMissing: Boolean;
begin
  Result := not RegKeyExists(HKLM64, 'SYSTEM\CurrentControlSet\Services\keyboard');
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  ResultCode: Integer;
begin
  Result := '';
  if DriverMissing and WizardIsTaskSelected('driver') and not DriverInstalled then
  begin
    ExtractTemporaryFile('install-interception.exe');
    if not ShellExec('runas', ExpandConstant('{tmp}\install-interception.exe'), '/install', '', SW_HIDE, ewWaitUntilTerminated, ResultCode) then
      Result := 'Driver belum dipasang. Izinkan UAC, atau batalkan pilihan pemasangan driver dan pasang nanti lewat Install Driver.cmd.'
    else if ResultCode <> 0 then
      Result := 'Pemasangan driver gagal. Kode: ' + IntToStr(ResultCode)
    else
      DriverInstalled := True;
  end;
end;

function NeedRestart: Boolean;
begin
  Result := DriverInstalled;
end;
