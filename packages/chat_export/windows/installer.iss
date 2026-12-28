; The installer of the Windows program. It installs for the person who runs it, so Windows asks for no administrator.
; ISCC /O<folder> /DVersion=1.0.0 installer.iss   packs what `flutter build windows` made, with the engine beside it.
#ifndef Version
  #define Version "1.0.0"
#endif

[Setup]
AppId={{0B7B1D0E-6C0B-4C4B-9B1C-2E5C1C5B7A11}
AppName=ייצוא שיחות
AppVersion={#Version}
DefaultDirName={autopf}\Chat Export
DisableProgramGroupPage=yes
DisableDirPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputBaseFilename=chat-export-windows
SetupIconFile=runner\resources\app_icon.ico
UninstallDisplayIcon={app}\chat_export.exe
WizardStyle=modern
Compression=lzma2/max
SolidCompression=yes

[Languages]
Name: "he"; MessagesFile: "compiler:Languages\Hebrew.isl"

[Files]
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion

[InstallDelete]
; What an older version had and this one does not.
Type: filesandordirs; Name: "{app}\engine"

[Icons]
Name: "{autoprograms}\ייצוא שיחות"; Filename: "{app}\chat_export.exe"
Name: "{autodesktop}\ייצוא שיחות"; Filename: "{app}\chat_export.exe"

[Run]
Filename: "{app}\chat_export.exe"; Description: "{cm:LaunchProgram,ייצוא שיחות}"; Flags: nowait postinstall

[UninstallDelete]
; The iPhones that trust this computer.
Type: filesandordirs; Name: "{userappdata}\com.roee1454\Chat Export"
