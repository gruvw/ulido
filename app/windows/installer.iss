; Installer of the Windows application, made with Inno Setup
; Used by scripts/build/windows.sh, which gives the values of the channel, see "Channels" in README.md

; never change the ids: Windows uses them to know which application to update
#define Id GetEnv("ULIDO_ID")
#if Id == ""
  #error Use scripts/build/windows.sh
#endif
#define IconName GetEnv("ULIDO_CHANNEL") == "release" ? "app_icon_release.ico" : "app_icon.ico"

#define Bundle "..\build\windows\x64\runner\Release"
#define Exe "ulido.exe"
; from windows/runner/Runner.rc
#define Name GetStringFileInfo(Bundle + "\" + Exe, "ProductName")
#define FullVersion GetStringFileInfo(Bundle + "\" + Exe, "ProductVersion")
; without the number after the +, only useful for Android
#define Version Pos("+", FullVersion) > 0 ? Copy(FullVersion, 1, Pos("+", FullVersion) - 1) : FullVersion

[Setup]
AppId={#Id}
AppName={#Name}
AppVersion={#Version}
AppVerName={#Name} {#Version}
AppPublisher=Ulido
AppPublisherURL=https://ulido.org
DefaultDirName={autopf}\{#Name}
DisableProgramGroupPage=yes
; only for the current user, does not need an administrator
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\dist
OutputBaseFilename=installer
SetupIconFile=runner\resources\{#IconName}
UninstallDisplayIcon={app}\{#Exe}
UninstallDisplayName={#Name}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"
Name: "fr"; MessagesFile: "compiler:Languages\French.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; Flags: unchecked

; the files of the previous version, the data of the user is in another folder
[InstallDelete]
Type: filesandordirs; Name: "{app}\data"

[Files]
Source: "{#Bundle}\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion

[Icons]
Name: "{autoprograms}\{#Name}"; Filename: "{app}\{#Exe}"
Name: "{autodesktop}\{#Name}"; Filename: "{app}\{#Exe}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#Exe}"; Description: "{cm:LaunchProgram,{#Name}}"; Flags: nowait postinstall skipifsilent
