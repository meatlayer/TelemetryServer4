!include "MUI2.nsh"
!include "LogicLib.nsh"

# Имя и файл инсталлятора
Name "Telemetry Server v4.2.2.6"
OutFile "Telemetry Server Setup 4.2.2.6.exe"

# Стандартный путь по умолчанию
InstallDir "$DOCUMENTS\Telemetry Server"

# Иконки и права
Icon "TelemetryServer.ico"
UninstallIcon "TelemetryServer.ico"
RequestExecutionLevel admin

# Страницы установки
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_LANGUAGE English

Section "Install"

    ; === Показываем подробности и предупреждаем пользователя ===
    SetDetailsView show
    DetailPrint "=============================================="
    DetailPrint "Removing previous version..."
    DetailPrint "This may take several minutes if there are many files."
    DetailPrint "Please wait, do not close the window."
    DetailPrint "=============================================="

    # 1. Пробуем удалить через штатный деинсталлятор из реестра
    ReadRegStr $0 HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\TelemetryServer" "UninstallString"
    ReadRegStr $4 HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\TelemetryServer" "InstallLocation"

    ${If} $0 != ""
    ${AndIf} ${FileExists} "$0"
        DetailPrint "Running previous uninstaller..."
        ${If} $4 != ""
            ExecWait '"$0" /S _?=$4'
        ${Else}
            ExecWait '"$0" /S'
        ${EndIf}
        DetailPrint "Previous uninstaller finished."
    ${EndIf}

    # 2. Всегда ищем и удаляем все папки по маске "$DOCUMENTS\Telemetry Server *"
    DetailPrint "Searching for old version folders..."

    FindFirst $2 $3 "$DOCUMENTS\Telemetry Server *"
    ${Do}
        ${If} $3 == ""
            ${Break}
        ${EndIf}

        ${If} $3 != "."
        ${AndIf} $3 != ".."
            ${If} ${FileExists} "$DOCUMENTS\$3\*.*"
                DetailPrint "Deleting: $DOCUMENTS\$3"
                RMDir /r "$DOCUMENTS\$3"
                DetailPrint "Deleted: $3"
            ${EndIf}
        ${EndIf}

        FindNext $2 $3
    ${Loop}
    FindClose $2

    DetailPrint "Cleanup completed."
    DetailPrint "=============================================="
    DetailPrint "Installing new version..."
    DetailPrint "=============================================="

    # 3. Установка новых файлов
    SetOutPath $INSTDIR
    File /r "server\*.*"

    # Ярлык
    CreateShortCut "$DESKTOP\Telemetry Server 4.lnk" "$INSTDIR\Ets2Telemetry.exe" "" "" 0

    # Создание деинсталлятора
    WriteUninstaller "$INSTDIR\uninstall.exe"

    # Запись в реестр
    WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\TelemetryServer" "DisplayName" "Telemetry Server v4.2.2.6"
    WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\TelemetryServer" "UninstallString" "$INSTDIR\uninstall.exe"
    WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\TelemetryServer" "InstallLocation" "$INSTDIR"
    WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\TelemetryServer" "DisplayIcon" "$INSTDIR\Ets2Telemetry.exe"
    WriteRegDWORD HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\TelemetryServer" "NoModify" 1
    WriteRegDWORD HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\TelemetryServer" "NoRepair" 1

SectionEnd

Section "Uninstall"
    DeleteRegKey HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\TelemetryServer"
    Delete "$DESKTOP\Telemetry Server 4.lnk"
    RMDir /r "$INSTDIR"
SectionEnd
