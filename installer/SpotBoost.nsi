Unicode true
RequestExecutionLevel user
SetCompressor /SOLID lzma

!include "MUI2.nsh"
!include "Sections.nsh"
!include "FileFunc.nsh"

!ifndef VERSION
  !define VERSION "0.2.4"
!endif
!ifndef SOURCE_DIR
  !error "SOURCE_DIR must point to the portable publish directory."
!endif
!ifndef OUTPUT_FILE
  !define OUTPUT_FILE "..\artifacts\installer\SpotBoost-Setup-x64.exe"
!endif
!ifndef APP_ICON
  !define APP_ICON "..\src\SpotBoost.App\Assets\SpotBoost.ico"
!endif

!define APP_NAME "SpotBoost"
!define APP_EXE "SpotBoost.exe"
!define APP_ID "SpotBoost"
!define UNINSTALL_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APP_ID}"

!define LEGACY_ID "SpotifyBooster"
!define LEGACY_NAME "Spotify Booster"
!define RUN_KEY "Software\Microsoft\Windows\CurrentVersion\Run"
Var legacyDir

Name "${APP_NAME}"
OutFile "${OUTPUT_FILE}"
InstallDir "$LOCALAPPDATA\Programs\SpotBoost"
Icon "${APP_ICON}"
UninstallIcon "${APP_ICON}"

VIProductVersion "${VERSION}.0"
VIAddVersionKey /LANG=1033 "ProductName" "${APP_NAME}"
VIAddVersionKey /LANG=1033 "FileDescription" "${APP_NAME} per-user installer"
VIAddVersionKey /LANG=1033 "FileVersion" "${VERSION}"
VIAddVersionKey /LANG=1033 "ProductVersion" "${VERSION}"
VIAddVersionKey /LANG=1033 "CompanyName" "SpotBoost"
VIAddVersionKey /LANG=1033 "LegalCopyright" "Copyright (c) 2026 SpotBoost contributors"

!define MUI_ABORTWARNING
!define MUI_ICON "${APP_ICON}"
!define MUI_UNICON "${APP_ICON}"
!define MUI_FINISHPAGE_RUN "$INSTDIR\${APP_EXE}"
!define MUI_FINISHPAGE_RUN_TEXT "Launch ${APP_NAME}"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"
!insertmacro MUI_LANGUAGE "French"

Section "${APP_NAME} (required)" SEC_MAIN
  SectionIn RO
  SetOutPath "$INSTDIR"
  File /oname=${APP_EXE} "${SOURCE_DIR}\SpotBoost-Portable-x64.exe"
  File "${SOURCE_DIR}\appsettings.json"
  File "${SOURCE_DIR}\LICENSE.txt"
  File "${SOURCE_DIR}\THIRD_PARTY_NOTICES.md"
  File /oname=SpotBoost.ico "${APP_ICON}"

  SetOutPath "$INSTDIR\licenses"
  File "${SOURCE_DIR}\licenses\NAUDIO-LICENSE.txt"
  File "${SOURCE_DIR}\licenses\DOTNET-LICENSE.txt"
  File "${SOURCE_DIR}\licenses\DOTNET-THIRD-PARTY-NOTICES.txt"
  File "${SOURCE_DIR}\licenses\NSIS-LICENSE.txt"
  SetOutPath "$INSTDIR"

  WriteRegStr HKCU "Software\SpotBoost" "InstallDir" "$INSTDIR"
  WriteUninstaller "$INSTDIR\Uninstall.exe"

  CreateDirectory "$SMPROGRAMS\SpotBoost"
  CreateShortcut "$SMPROGRAMS\SpotBoost\SpotBoost.lnk" "$INSTDIR\${APP_EXE}" "" "$INSTDIR\SpotBoost.ico"
  CreateShortcut "$SMPROGRAMS\SpotBoost\Uninstall SpotBoost.lnk" "$INSTDIR\Uninstall.exe"

  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayName" "${APP_NAME}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayIcon" "$INSTDIR\SpotBoost.ico"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "Publisher" "SpotBoost"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegStr HKCU "${UNINSTALL_KEY}" "QuietUninstallString" '"$INSTDIR\Uninstall.exe" /S'
  WriteRegDWORD HKCU "${UNINSTALL_KEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINSTALL_KEY}" "NoRepair" 1

  StrCmp $legacyDir "" legacyCleanupDone
  ClearErrors
  Delete "$legacyDir\${LEGACY_ID}.exe"
  IfErrors 0 legacyExecutableRemoved
  MessageBox MB_OK|MB_ICONSTOP "Fermez ${LEGACY_NAME}, puis relancez cet installateur." /SD IDOK
  Abort
legacyExecutableRemoved:
  ReadRegStr $0 HKCU "${RUN_KEY}" "${LEGACY_NAME}"
  StrCmp $0 '"$legacyDir\${LEGACY_ID}.exe" --minimized' 0 +2
  DeleteRegValue HKCU "${RUN_KEY}" "${LEGACY_NAME}"
  Delete "$DESKTOP\${LEGACY_NAME}.lnk"
  Delete "$SMPROGRAMS\${LEGACY_NAME}\${LEGACY_NAME}.lnk"
  Delete "$SMPROGRAMS\${LEGACY_NAME}\Uninstall ${LEGACY_NAME}.lnk"
  RMDir "$SMPROGRAMS\${LEGACY_NAME}"
  Delete "$legacyDir\${LEGACY_ID}.ico"
  StrCmp $legacyDir $INSTDIR legacyRegistryCleanup
  Delete "$legacyDir\appsettings.json"
  Delete "$legacyDir\LICENSE.txt"
  Delete "$legacyDir\THIRD_PARTY_NOTICES.md"
  Delete "$legacyDir\licenses\NAUDIO-LICENSE.txt"
  Delete "$legacyDir\licenses\DOTNET-LICENSE.txt"
  Delete "$legacyDir\licenses\DOTNET-THIRD-PARTY-NOTICES.txt"
  Delete "$legacyDir\licenses\NSIS-LICENSE.txt"
  RMDir "$legacyDir\licenses"
  Delete "$legacyDir\Uninstall.exe"
  RMDir "$legacyDir"
legacyRegistryCleanup:
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\${LEGACY_ID}"
  DeleteRegKey HKCU "Software\${LEGACY_ID}"
legacyCleanupDone:
  ReadRegStr $0 HKCU "Software\Microsoft\Windows\CurrentVersion\Run" "SpotBoost"
  StrCpy $1 '"$INSTDIR\${APP_EXE}" --minimized'
  StrCmp $0 $1 0 +2
  DeleteRegValue HKCU "Software\Microsoft\Windows\CurrentVersion\Run" "SpotBoost"
SectionEnd

Section /o "Desktop shortcut" SEC_DESKTOP
  CreateShortcut "$DESKTOP\SpotBoost.lnk" "$INSTDIR\${APP_EXE}" "" "$INSTDIR\SpotBoost.ico"
SectionEnd

Section /o "Start automatically when I sign in" SEC_AUTOSTART
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Run" "SpotBoost" '"$INSTDIR\${APP_EXE}" --minimized'
SectionEnd

Function .onInit
  ; Wait for the updater's process to release binaries before replacing them.
  ${GetParameters} $0
  ${GetOptions} $0 "/UPDATEPID=" $1
  StrCmp $1 "" updateWaitDone
  System::Call 'kernel32::OpenProcess(i 0x100000, i 0, i r1) p.r2'
  StrCmp $2 0 updateWaitDone
  System::Call 'kernel32::WaitForSingleObject(p r2, i 30000) i.r3'
  System::Call 'kernel32::CloseHandle(p r2)'
  StrCmp $3 0 updateWaitDone
  MessageBox MB_OK|MB_ICONSTOP "SpotBoost est encore ouvert. Quittez-le puis relancez cet installateur."
  Abort
updateWaitDone:
  ; Preserve the user's existing autostart choice during an in-place update.
  ; The user can still clear the component checkbox to disable it explicitly.
  ReadRegStr $legacyDir HKCU "Software\${LEGACY_ID}" "InstallDir"
  StrCmp $legacyDir "" checkCurrentStartup
  ReadRegStr $0 HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\${LEGACY_ID}" "InstallLocation"
  StrCmp $0 $legacyDir 0 ignoreLegacy
  IfFileExists "$legacyDir\${LEGACY_ID}.exe" 0 ignoreLegacy
  IfFileExists "$DESKTOP\${LEGACY_NAME}.lnk" 0 checkLegacyStartup
  !insertmacro SelectSection ${SEC_DESKTOP}
checkLegacyStartup:
  ReadRegStr $0 HKCU "${RUN_KEY}" "${LEGACY_NAME}"
  StrCmp $0 '"$legacyDir\${LEGACY_ID}.exe" --minimized' selectStartup checkCurrentStartup
ignoreLegacy:
  StrCpy $legacyDir ""
checkCurrentStartup:
  ReadRegStr $0 HKCU "Software\Microsoft\Windows\CurrentVersion\Run" "SpotBoost"
  StrCpy $1 '"$INSTDIR\${APP_EXE}" --minimized'
  StrCmp $0 $1 0 autostartSelectionDone
selectStartup:
  SectionGetFlags ${SEC_AUTOSTART} $2
  IntOp $2 $2 | ${SF_SELECTED}
  SectionSetFlags ${SEC_AUTOSTART} $2
autostartSelectionDone:
FunctionEnd

LangString DESC_MAIN ${LANG_ENGLISH} "Installs SpotBoost for the current Windows user. No administrator access is required."
LangString DESC_DESKTOP ${LANG_ENGLISH} "Creates a shortcut on the desktop."
LangString DESC_AUTOSTART ${LANG_ENGLISH} "Starts SpotBoost automatically after you sign in."
LangString DESC_MAIN ${LANG_FRENCH} "Installe SpotBoost pour l'utilisateur Windows actuel. Aucun accès administrateur n'est requis."
LangString DESC_DESKTOP ${LANG_FRENCH} "Crée un raccourci sur le Bureau."
LangString DESC_AUTOSTART ${LANG_FRENCH} "Lance SpotBoost automatiquement à l'ouverture de session."

!insertmacro MUI_FUNCTION_DESCRIPTION_BEGIN
  !insertmacro MUI_DESCRIPTION_TEXT ${SEC_MAIN} $(DESC_MAIN)
  !insertmacro MUI_DESCRIPTION_TEXT ${SEC_DESKTOP} $(DESC_DESKTOP)
  !insertmacro MUI_DESCRIPTION_TEXT ${SEC_AUTOSTART} $(DESC_AUTOSTART)
!insertmacro MUI_FUNCTION_DESCRIPTION_END

Section "Uninstall"
  ReadRegStr $0 HKCU "Software\Microsoft\Windows\CurrentVersion\Run" "SpotBoost"
  StrCpy $1 '"$INSTDIR\${APP_EXE}" --minimized'
  StrCmp $0 $1 0 +2
  DeleteRegValue HKCU "Software\Microsoft\Windows\CurrentVersion\Run" "SpotBoost"
  Delete "$DESKTOP\SpotBoost.lnk"
  RMDir /r "$SMPROGRAMS\SpotBoost"

  Delete "$INSTDIR\${APP_EXE}"
  Delete "$INSTDIR\appsettings.json"
  Delete "$INSTDIR\LICENSE.txt"
  Delete "$INSTDIR\THIRD_PARTY_NOTICES.md"
  Delete "$INSTDIR\licenses\NAUDIO-LICENSE.txt"
  Delete "$INSTDIR\licenses\DOTNET-LICENSE.txt"
  Delete "$INSTDIR\licenses\DOTNET-THIRD-PARTY-NOTICES.txt"
  Delete "$INSTDIR\licenses\NSIS-LICENSE.txt"
  RMDir "$INSTDIR\licenses"
  Delete "$INSTDIR\SpotBoost.ico"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"

  DeleteRegKey HKCU "${UNINSTALL_KEY}"
  DeleteRegKey HKCU "Software\SpotBoost"

  IfSilent preserveConfig
  MessageBox MB_YESNO|MB_ICONQUESTION "Delete local settings and logs in $LOCALAPPDATA\SpotBoost?" IDNO preserveConfig
  RMDir /r "$LOCALAPPDATA\SpotBoost"
preserveConfig:
SectionEnd
