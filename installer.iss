#define AppName "HEIC to JPEG"
#define AppVersion "1.1.1"

[Setup]
AppId={{B6A7340C-16D1-476C-8B89-5D5409B9215B}
AppName={#AppName}
AppVersion={#AppVersion}
DefaultDirName={localappdata}\Programs\HEIC to JPEG
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
DisableProgramGroupPage=yes
OutputDir=dist
OutputBaseFilename=HEIC-to-JPEG-Setup-{#AppVersion}
SetupIconFile=app-icon.ico
UninstallDisplayIcon={app}\HEIC to JPEG.exe
Compression=lzma2/fast
SolidCompression=yes
WizardStyle=modern
ChangesAssociations=yes
InfoAfterFile=INSTALL-README.txt
CloseApplications=yes

[Files]
Source: "LICENSE"; DestDir: "{app}"; Flags: ignoreversion
Source: "dist\installer-app\HEIC to JPEG\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "INSTALL-README.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "heic_to_jpeg.py"; DestDir: "{app}\source"; Flags: ignoreversion
Source: "requirements.txt"; DestDir: "{app}\source"; Flags: ignoreversion
Source: "licenses\*"; DestDir: "{app}\licenses"; Flags: ignoreversion
Source: "THIRD-PARTY-NOTICES.txt"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{userprograms}\HEIC to JPEG"; Filename: "{app}\HEIC to JPEG.exe"

[Registry]
Root: HKCU; Subkey: "Software\Classes\SystemFileAssociations\.heic\shell\ConvertToJpeg"; ValueType: string; ValueData: "Convert to JPEG"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\SystemFileAssociations\.heic\shell\ConvertToJpeg"; ValueType: string; ValueName: "Icon"; ValueData: """{app}\HEIC to JPEG.exe"",0"
Root: HKCU; Subkey: "Software\Classes\SystemFileAssociations\.heic\shell\ConvertToJpeg"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKCU; Subkey: "Software\Classes\SystemFileAssociations\.heic\shell\ConvertToJpeg\command"; ValueType: string; ValueData: """{app}\HEIC to JPEG.exe"" --explorer ""%1"""
Root: HKCU; Subkey: "Software\Classes\SystemFileAssociations\.heif\shell\ConvertToJpeg"; ValueType: string; ValueData: "Convert to JPEG"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\SystemFileAssociations\.heif\shell\ConvertToJpeg"; ValueType: string; ValueName: "Icon"; ValueData: """{app}\HEIC to JPEG.exe"",0"
Root: HKCU; Subkey: "Software\Classes\SystemFileAssociations\.heif\shell\ConvertToJpeg"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKCU; Subkey: "Software\Classes\SystemFileAssociations\.heif\shell\ConvertToJpeg\command"; ValueType: string; ValueData: """{app}\HEIC to JPEG.exe"" --explorer ""%1"""
