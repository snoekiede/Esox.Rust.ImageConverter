[Setup]
AppId={{4F1627BF-C14D-4D38-AB1A-C3495A7EE793}}
AppName=EsoxConvert
AppVersion=0.1.0
AppPublisher=EsoxConvert
DefaultDirName={autopf64}\EsoxConvert
DefaultGroupName=EsoxConvert
OutputBaseFilename=EsoxConvert-Setup-Machine
OutputDir=..\target\installer
Compression=lzma
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=admin
ArchitecturesInstallIn64BitMode=x64compatible

[Tasks]
Name: "modifypath"; Description: "Add EsoxConvert to the system PATH"; GroupDescription: "Additional tasks:"; Flags: checkedonce

[Files]
Source: "..\target\release\EsoxConvert.exe"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\EsoxConvert"; Filename: "{app}\EsoxConvert.exe"

[Code]
function AppendToSystemPath(const NewEntry: string): Boolean;
var
  CurrentPath: string;
  UpdatedPath: string;
begin
  if not RegQueryStringValue(HKLM, 'SYSTEM\CurrentControlSet\Control\Session Manager\Environment', 'Path', CurrentPath) then
    CurrentPath := '';

  if CurrentPath = '' then
    UpdatedPath := NewEntry
  else if Pos(';' + Lowercase(NewEntry) + ';', ';' + Lowercase(CurrentPath) + ';') > 0 then
    UpdatedPath := CurrentPath
  else
    UpdatedPath := CurrentPath + ';' + NewEntry;

  Result := CurrentPath <> UpdatedPath;

  if Result then
    RegWriteExpandStringValue(HKLM, 'SYSTEM\CurrentControlSet\Control\Session Manager\Environment', 'Path', UpdatedPath);
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if (CurStep = ssPostInstall) and WizardIsTaskSelected('modifypath') then
    AppendToSystemPath(ExpandConstant('{app}'));
end;

