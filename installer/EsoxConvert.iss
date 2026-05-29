[Setup]
AppId={{7E7A84D9-2A53-4B50-8E1F-0B5D1A0FD7A2}}
AppName=EsoxConvert
AppVersion=0.1.0
AppPublisher=EsoxConvert
DefaultDirName={localappdata}\Programs\EsoxConvert
DefaultGroupName=EsoxConvert
OutputBaseFilename=EsoxConvert-Setup
OutputDir=..\target\installer
Compression=lzma
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=lowest

[Tasks]
Name: "modifypath"; Description: "Add EsoxConvert to the PATH"; GroupDescription: "Additional tasks:"; Flags: checkedonce

[Files]
Source: "..\target\release\EsoxConvert.exe"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\EsoxConvert"; Filename: "{app}\EsoxConvert.exe"

[Code]
function AppendToPath(const NewEntry: string): Boolean;
var
  CurrentPath: string;
  UpdatedPath: string;
begin
  if not RegQueryStringValue(HKCU, 'Environment', 'Path', CurrentPath) then
    CurrentPath := '';

  if CurrentPath = '' then
    UpdatedPath := NewEntry
  else if Pos(';' + Lowercase(NewEntry) + ';', ';' + Lowercase(CurrentPath) + ';') > 0 then
    UpdatedPath := CurrentPath
  else
    UpdatedPath := CurrentPath + ';' + NewEntry;

  Result := CurrentPath <> UpdatedPath;

  if Result then
    RegWriteExpandStringValue(HKCU, 'Environment', 'Path', UpdatedPath);
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if (CurStep = ssPostInstall) and WizardIsTaskSelected('modifypath') then
    AppendToPath(ExpandConstant('{app}'));
end;

