; SPDX-License-Identifier: GPL-3.0-or-later
; Copyright (C) 2026 OM1PU
;
; Inno Setup 6 script. Build it through installer\package.ps1, which publishes the app and passes
; AppVersion, SourceDir and OutputDir. User data in %APPDATA%\SstvStudio is never touched by the installer
; or the uninstaller.

#ifndef AppVersion
  #error Run installer\package.ps1, or pass /DAppVersion=x.y.z /DSourceDir=... /DOutputDir=...
#endif

[Setup]
; Never change AppId: upgrades and the uninstaller find earlier installs by it.
AppId={{6F1C2E7A-4B8D-4E2A-9C3F-5D7B8A1E0C42}
AppName=SSTV Studio
AppVersion={#AppVersion}
AppVerName=SSTV Studio {#AppVersion}
AppPublisher=Michal OM1PU
AppCopyright=Copyright (C) 2026 Michal OM1PU
DefaultDirName={autopf}\SSTV Studio
DefaultGroupName=SSTV Studio
DisableProgramGroupPage=yes
; Per-user install by default (no administrator rights); the dialog offers an install for all users.
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
LicenseFile={#SourceDir}\LICENSE
SetupIconFile=..\src\SstvStudio\Assets\app.ico
UninstallDisplayIcon={app}\SstvStudio.exe
OutputDir={#OutputDir}
OutputBaseFilename=SstvStudio-{#AppVersion}-win-x64-setup
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
; Closes a running copy before files are replaced.
CloseApplications=yes
RestartApplications=no

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[InstallDelete]
; An installed copy must never run in portable mode.
Type: files; Name: "{app}\portable.txt"

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Excludes: "portable.txt"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\SSTV Studio"; Filename: "{app}\SstvStudio.exe"
Name: "{autodesktop}\SSTV Studio"; Filename: "{app}\SstvStudio.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\SstvStudio.exe"; Description: "{cm:LaunchProgram,SSTV Studio}"; Flags: nowait postinstall skipifsilent
