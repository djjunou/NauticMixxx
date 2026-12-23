Unicode true
RequestExecutionLevel user
Name "NauticMixxx CDJ2"
OutFile "${OUTPUT}"
InstallDir "$LOCALAPPDATA\Programs\NauticMixxxCDJ2"
InstallDirRegKey HKCU "Software\NauticMixxxCDJ2" "InstallDir"
SetCompressor /SOLID lzma
Icon "${ICON}"
UninstallIcon "${ICON}"
VIProductVersion "${VERSION}.0"
VIAddVersionKey "ProductName" "NauticMixxx CDJ2"
VIAddVersionKey "FileDescription" "NauticMixxx CDJ2 Windows installer"
VIAddVersionKey "CompanyName" "NauticMixxx contributors"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "ProductVersion" "${VERSION}"

!include "MUI2.nsh"
!include "FileFunc.nsh"
!define MUI_ABORTWARNING
!define MUI_ICON "${ICON}"
!define MUI_UNICON "${ICON}"
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"
!insertmacro MUI_LANGUAGE "Spanish"

Section "NauticMixxx CDJ2" MainSection
  SetShellVarContext current
  SetOutPath "$INSTDIR"
  File /r "${PAYLOAD}\runtime\*"
  File "${PAYLOAD}\LICENSE"
  File "${PAYLOAD}\THIRD_PARTY_NOTICES.md"
  SetOutPath "$LOCALAPPDATA\NauticMixxxCDJ2\skins\XDJ_RX3_Mixxx"
  File /r "${PAYLOAD}\skins\XDJ_RX3_Mixxx\*"
  SetOutPath "$LOCALAPPDATA\NauticMixxxCDJ2\skins\CDJ2_Split_Nautic"
  File /r "${PAYLOAD}\skins\CDJ2_Split_Nautic\*"
  SetOutPath "$LOCALAPPDATA\NauticMixxxCDJ2\controllers"
  File /r "${PAYLOAD}\controllers\Hercules_DJControl_Inpulse_500_RX3\*"
  File /r "${PAYLOAD}\controllers\Pioneer_DDJ_FLX4_RX3\*"
  File /r "${PAYLOAD}\controllers\Pioneer_DDJ_FLX6_RX3\*"
  File /r "${PAYLOAD}\controllers\Pioneer_Roland_RX3\*"
  SetOutPath "$LOCALAPPDATA\NauticMixxxCDJ2\effects\chains"
  File /r "${PAYLOAD}\effects\chains\*"
  InitPluginsDir
  SetOutPath "$PLUGINSDIR"
  File /oname=profile.cfg "${PAYLOAD}\profile\XDJ_RX3_Mixxx.profile.cfg"
  File /oname=configure-profile.ps1 "${PROFILE_SCRIPT}"
  ; An integrated upgrade refreshes app-owned resources without rewriting the
  ; existing user configuration or effects. Fresh profiles still use English.
  ${GetParameters} $2
  ClearErrors
  ${GetOptions} $2 "/UPDATE" $3
  IfErrors configure_profile
  IfFileExists "$LOCALAPPDATA\NauticMixxxCDJ2\mixxx.cfg" preserve_profile configure_profile
  configure_profile:
  nsExec::ExecToStack '"$SYSDIR\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "$PLUGINSDIR\configure-profile.ps1" -Profile "$LOCALAPPDATA\NauticMixxxCDJ2" -Template "$PLUGINSDIR\profile.cfg"'
  Pop $0
  Pop $1
  StrCmp $0 "0" +3 0
    MessageBox MB_ICONSTOP "NauticMixxx CDJ2 could not configure its Windows profile: $1"
    Abort
  preserve_profile:
  SetOutPath "$INSTDIR"
  WriteUninstaller "$INSTDIR\Uninstall-NauticMixxxCDJ2.exe"
  WriteRegStr HKCU "Software\NauticMixxxCDJ2" "InstallDir" "$INSTDIR"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NauticMixxxCDJ2" "DisplayName" "NauticMixxx CDJ2"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NauticMixxxCDJ2" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NauticMixxxCDJ2" "Publisher" "NauticMixxx contributors"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NauticMixxxCDJ2" "DisplayIcon" "$INSTDIR\NauticMixxx.exe"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NauticMixxxCDJ2" "UninstallString" '"$INSTDIR\Uninstall-NauticMixxxCDJ2.exe"'
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NauticMixxxCDJ2" "NoModify" 1
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NauticMixxxCDJ2" "NoRepair" 1
  CreateDirectory "$SMPROGRAMS\NauticMixxx CDJ2"
  CreateShortcut "$SMPROGRAMS\NauticMixxx CDJ2\NauticMixxx CDJ2.lnk" "$INSTDIR\NauticMixxx.exe" '--settings-path "$LOCALAPPDATA\NauticMixxxCDJ2"' "$INSTDIR\NauticMixxx.exe" 0
  CreateShortcut "$SMPROGRAMS\NauticMixxx CDJ2\Uninstall NauticMixxx CDJ2.lnk" "$INSTDIR\Uninstall-NauticMixxxCDJ2.exe"
  CreateShortcut "$DESKTOP\NauticMixxx CDJ2.lnk" "$INSTDIR\NauticMixxx.exe" '--settings-path "$LOCALAPPDATA\NauticMixxxCDJ2"' "$INSTDIR\NauticMixxx.exe" 0
SectionEnd

Section "Uninstall"
  SetShellVarContext current
  Delete "$DESKTOP\NauticMixxx CDJ2.lnk"
  RMDir /r "$SMPROGRAMS\NauticMixxx CDJ2"
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NauticMixxxCDJ2"
  DeleteRegKey HKCU "Software\NauticMixxxCDJ2"
  RMDir /r "$INSTDIR"
  ; Keep the user's music library and settings in LOCALAPPDATA\NauticMixxxCDJ2.
SectionEnd
