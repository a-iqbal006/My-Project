@echo off
setlocal

:: ---------------- SETTINGS (edit icons here) ----------------
set "FLAG_FILE=%LOCALAPPDATA%\lid_toggle.flag"
set "SLEEP_ICON=%SystemRoot%\System32\shell32.dll,330"
set "ACTIVE_ICON=%SystemRoot%\System32\shell32.dll,221"
set "SCRIPT=%~f0"
set "WORKDIR=%~dp0"
:: -------------------------------------------------------------

:: Find the real Desktop folder (works with OneDrive-redirected Desktop)
for /f "usebackq delims=" %%D in (`powershell -NoProfile -Command "[Environment]::GetFolderPath('Desktop')"`) do set "DESKTOP=%%D"
set "SHORTCUT=%DESKTOP%\Toggle Lid Mode.lnk"

if exist "%FLAG_FILE%" (
    del "%FLAG_FILE%" >nul 2>&1
    powercfg -setacvalueindex SCHEME_CURRENT SUB_BUTTONS LIDACTION 1
    powercfg -setdcvalueindex SCHEME_CURRENT SUB_BUTTONS LIDACTION 1
    powercfg -SetActive SCHEME_CURRENT
    echo ==============================================
    echo [NORMAL MODE] Lid close is now set to: SLEEP
    echo ==============================================
    call :SetIcon "%SLEEP_ICON%"
) else (
    type nul > "%FLAG_FILE%"
    powercfg -setacvalueindex SCHEME_CURRENT SUB_BUTTONS LIDACTION 0
    powercfg -setdcvalueindex SCHEME_CURRENT SUB_BUTTONS LIDACTION 0
    powercfg -SetActive SCHEME_CURRENT
    echo ==============================================
    echo [ACTIVE MODE] Lid close is now set to: DO NOTHING
    echo ==============================================
    call :SetIcon "%ACTIVE_ICON%"
)

:: Refresh icon cache so the new icon appears immediately
powershell -NoProfile -Command "$code = '[DllImport(\"shell32.dll\")] public static extern void SHChangeNotify(int wEventId, int uFlags, IntPtr dwItem1, IntPtr dwItem2);'; Add-Type -MemberDefinition $code -Name ShellAPI -Namespace Win32; [Win32.ShellAPI]::SHChangeNotify(0x08000000, 0, [IntPtr]::Zero, [IntPtr]::Zero)"

timeout /t 2 >nul
endlocal
exit /b

:: Creates the shortcut if missing, then applies the given icon
:SetIcon
powershell -NoProfile -Command "$ws = New-Object -ComObject WScript.Shell; $s = $ws.CreateShortcut('%SHORTCUT%'); $s.TargetPath = '%SCRIPT%'; $s.WorkingDirectory = '%WORKDIR%'; $s.IconLocation = '%~1'; $s.Save()"
exit /b