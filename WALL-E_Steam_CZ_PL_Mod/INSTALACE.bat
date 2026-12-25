@echo off
setlocal EnableExtensions EnableDelayedExpansion
title WALL-E Steam - CZ / PL Lokalizace (Installer)
color 0B

set "SCRIPT_DIR=%~dp0"
if "!SCRIPT_DIR:~-1!"=="\" set "SCRIPT_DIR=!SCRIPT_DIR:~0,-1!"

:: ============================================================================
:: 1. Overeni, ze uzivatel rozbalil cely ZIP archiv (Verify extracted files)
:: ============================================================================
if not exist "!SCRIPT_DIR!\data_cz\WALL-E\trtext\tt11.pc" goto :MISSING_FILES
if not exist "!SCRIPT_DIR!\data_pl\WALL-E\trtext\tt08.pc" goto :MISSING_FILES
if not exist "!SCRIPT_DIR!\data_common\WALL-E\DATAS\FONTES.DPC" goto :MISSING_FILES
if not exist "!SCRIPT_DIR!\data_common\WALL-E\initlib.tsc" goto :MISSING_FILES
if not exist "!SCRIPT_DIR!\data_common\WALL-E\VIDEOS\NTSC\1\01.bik" goto :MISSING_FILES

:: ============================================================================
:: 2. Automaticke vyhledani Steam slozky hry WALL-E (Registry + libraryfolders.vdf)
:: ============================================================================
set "GAME_ROOT="
set "GAME_DIR="
call :FIND_STEAM_GAME

if defined GAME_DIR goto :CHECK_ENV

:: ============================================================================
:: 2b. Rucni vyber slozky hry (Manual folder selection: drag-drop / path / GUI)
:: ============================================================================
:MANUAL_PATH
cls
echo ============================================================================
echo   WALL-E (Steam) - Rucni vyber slozky hry / Wybor folderu / Select Folder
echo ============================================================================
echo.
if defined GAME_ROOT (
    echo   Aktualne vybrana slozka : !GAME_ROOT!
    echo.
)
echo [CZ] Zadejte nebo pretahnete slozku hry "WALL E" do tohoto okna a stisknete ENTER
echo      (napr. D:\SteamLibrary\steamapps\common\WALL E)
echo      Nebo napiste B pro vyber slozky v okne Windows.
echo.
echo [PL] Wpisz lub przeciagnij folder gry "WALL E" do tego okna i nacisnij ENTER.
echo      Lub wpisz B, aby wybrac folder w oknie Windows.
echo.
echo [EN] Type or drag-and-drop the "WALL E" game folder here and press ENTER.
echo      Or type B to open the Windows folder picker.
echo.
if defined GAME_DIR (
    echo   [B] Vybrat slozku v okne Windows / Przegladaj / Browse
    echo   [Z] Zpet do menu / Wstecz / Back
    echo   [Q] Konec / Wyjscie / Exit
) else (
    echo   [B] Vybrat slozku v okne Windows / Przegladaj / Browse
    echo   [Q] Konec / Wyjscie / Exit
)
echo.
set "USER_INPUT="
set /p "USER_INPUT=Cesta / Sciezka / Path [B/Z/Q]: "
if not defined USER_INPUT goto :MANUAL_PATH
set "USER_INPUT=!USER_INPUT:"=!"
if not defined USER_INPUT goto :MANUAL_PATH
if /i "!USER_INPUT!"=="Q" goto :END_EXIT
if /i "!USER_INPUT!"=="Z" (
    if defined GAME_DIR goto :MAIN_MENU
    goto :MANUAL_PATH
)
if /i "!USER_INPUT!"=="B" (
    call :BROWSE_FOLDER
    if not defined USER_INPUT goto :MANUAL_PATH
)

set "PREV_ROOT=!GAME_ROOT!"
set "PREV_DIR=!GAME_DIR!"
set "GAME_ROOT="
set "GAME_DIR="
call :CHECK_GAME_PATH "!USER_INPUT!"
if defined GAME_DIR goto :CHECK_ENV

set "GAME_ROOT=!PREV_ROOT!"
set "GAME_DIR=!PREV_DIR!"
echo.
echo [^^!] V teto slozce nebyl nalezen soubor WALL-E.exe^^! Zkuste to prosim znovu.
echo [^^!] Nie znaleziono pliku WALL-E.exe w tym folderze^^! Sprobuj ponownie.
echo [^^!] WALL-E.exe not found in that folder^^! Please try again.
echo.
pause
goto :MANUAL_PATH

:: ============================================================================
:: 3. Kontrola bezici hry a opravneni k zapisu (Running process & write check)
:: ============================================================================
:CHECK_ENV
set "BACKUP_DIR=!GAME_ROOT!\_EN_Backup"

tasklist /FI "IMAGENAME eq WALL-E.exe" < nul 2>nul | find /i "WALL-E.exe" >nul
if not errorlevel 1 goto :GAME_RUNNING

if exist "!GAME_DIR!\_mod_write_test.tmp" del /f /q "!GAME_DIR!\_mod_write_test.tmp" >nul 2>&1
echo test > "!GAME_DIR!\_mod_write_test.tmp" 2>nul
if not exist "!GAME_DIR!\_mod_write_test.tmp" goto :PERM_ERROR
del /f /q "!GAME_DIR!\_mod_write_test.tmp" >nul 2>&1
goto :MAIN_MENU

:GAME_RUNNING
cls
echo ============================================================================
echo   POZOR / UWAGA / WARNING
echo ============================================================================
echo.
echo [CZ] Hra WALL-E prave bezi^^! Nejprve hru ukoncete a pak pokracujte.
echo [PL] Gra WALL-E jest uruchomiona^^! Najpierw zamknij gre.
echo [EN] WALL-E is currently running^^! Please close the game first.
echo.
pause
goto :CHECK_ENV

:PERM_ERROR
cls
echo ============================================================================
echo   CHYBA OPRAVNENI / BRAK UPRAWNIEN / PERMISSION ERROR
echo ============================================================================
echo.
echo [CZ] Nemam opravneni zapisovat do slozky:
echo      "!GAME_DIR!"
echo      Kliknete na INSTALACE.bat pravym tlacitkem a zvolte:
echo      "Spustit jako spravce" (Run as administrator).
echo.
echo [PL] Brak uprawnien do zapisu w folderze gry.
echo      Kliknij prawym przyciskiem na INSTALACE.bat i wybierz:
echo      "Uruchom jako administrator".
echo.
pause
goto :END_EXIT

:: ============================================================================
:: 4. Hlavni menu (Main Menu)
:: ============================================================================
:MAIN_MENU
set "CUR_LANG=Anglictina / English (Steam)"
if not exist "!GAME_DIR!\LangDef.tsc" goto :MENU_BACKUP_STATUS
findstr /c:"	11	11	1	" "!GAME_DIR!\LangDef.tsc" >nul 2>&1
if not errorlevel 1 set "CUR_LANG=Cestina (CZ)"
findstr /c:"	8	8	0	" "!GAME_DIR!\LangDef.tsc" >nul 2>&1
if not errorlevel 1 set "CUR_LANG=Polski (PL)"

:MENU_BACKUP_STATUS
set "BACKUP_STATUS=Ne / Nie / No"
if exist "!BACKUP_DIR!\backup_ok.flag" set "BACKUP_STATUS=Ano / Tak / Yes (_EN_Backup)"

cls
echo ============================================================================
echo   WALL-E (Steam) - Lokalizacni instalator (CZ + PL)
echo   Czcionka z diakrytyka + napisy + pelny dubbing + dubbing w filmach
echo ============================================================================
echo.
echo   Slozka hry / Folder gry : !GAME_ROOT!
echo   Aktualni jazyk / Jezyk  : !CUR_LANG!
echo   Zaloha EN / Kopia EN    : !BACKUP_STATUS!
echo.
echo ----------------------------------------------------------------------------
echo   Vyberte akci / Wybierz opcje / Choose an option:
echo ----------------------------------------------------------------------------
echo.
echo   [1] Nainstalovat CESTINU (CZ dabing + titulky)
echo   [2] Zainstalowac POLSKI (PL dubbing + napisy)
echo   [3] Obnovit puvodni ANGLICTINU (Odinstalovat mod)
echo   [4] Zmenit slozku hry rucne (Zmien folder gry / Change game folder)
echo.
echo   [0] Konec / Wyjscie / Exit
echo.
set "CHOICE="
set /p "CHOICE=Vase volba / Wybor [1/2/3/4/0]: "

if "!CHOICE!"=="1" goto :INSTALL_CZ
if "!CHOICE!"=="2" goto :INSTALL_PL
if "!CHOICE!"=="3" goto :RESTORE_EN
if "!CHOICE!"=="4" goto :MANUAL_PATH
if "!CHOICE!"=="0" goto :END_EXIT
goto :MAIN_MENU

:: ============================================================================
:: 5. Instalace CESTINY (CZ)
:: ============================================================================
:INSTALL_CZ
cls
echo ============================================================================
echo   Instaluji CESTINU (CZ dabing + titulky + videa + cesky font)...
echo ============================================================================
echo.

call :DO_BACKUP
if errorlevel 1 goto :COPY_ERROR

call :INSTALL_COMMON
if errorlevel 1 goto :COPY_ERROR

echo [3/3] Kopiruji ceske texty, konfiguraci a zvukovou banku...
copy /y "!SCRIPT_DIR!\data_cz\WALL-E\LangDef.tsc" "!GAME_DIR!\LangDef.tsc" >nul
if errorlevel 1 goto :COPY_ERROR

if not exist "!GAME_DIR!\trtext" mkdir "!GAME_DIR!\trtext"
copy /y "!SCRIPT_DIR!\data_cz\WALL-E\trtext\tt11.pc" "!GAME_DIR!\trtext\tt11.pc" >nul
if errorlevel 1 goto :COPY_ERROR

call :ENSURE_FILE "!SCRIPT_DIR!\data_cz\WALL-E\Music\DIALOG\11.sdx" "!GAME_DIR!\Music\DIALOG\11.sdx" "14631564"
if errorlevel 1 goto :COPY_ERROR

call :ENSURE_FILE "!SCRIPT_DIR!\data_cz\WALL-E\DATAS\LEGAL_11.DPC" "!GAME_DIR!\DATAS\LEGAL_11.DPC" "284672"
if errorlevel 1 goto :COPY_ERROR

echo.
echo ============================================================================
echo   HOTOVO^^! Nyni muzete hru spustit primo ze Steamu.
echo ============================================================================
echo.
echo   Nainstalovano: Cestina (CZ texty, cesky font, CZ dabing ve hre i videich).
echo   Puvodni anglicke soubory jsou zalohovany v:
echo   !BACKUP_DIR!
echo.
pause
goto :MAIN_MENU

:: ============================================================================
:: 6. Instalace POLSTINY (PL)
:: ============================================================================
:INSTALL_PL
cls
echo ============================================================================
echo   Instalowanie jezyka POLSKIEGO (PL dubbing + napisy + filmy + czcionka)...
echo ============================================================================
echo.

call :DO_BACKUP
if errorlevel 1 goto :COPY_ERROR

call :INSTALL_COMMON
if errorlevel 1 goto :COPY_ERROR

echo [3/3] Kopiowanie polskich napisow, konfiguracji i dubbingu...
copy /y "!SCRIPT_DIR!\data_pl\WALL-E\LangDef.tsc" "!GAME_DIR!\LangDef.tsc" >nul
if errorlevel 1 goto :COPY_ERROR

if not exist "!GAME_DIR!\trtext" mkdir "!GAME_DIR!\trtext"
copy /y "!SCRIPT_DIR!\data_pl\WALL-E\trtext\tt08.pc" "!GAME_DIR!\trtext\tt08.pc" >nul
if errorlevel 1 goto :COPY_ERROR

call :ENSURE_FILE "!SCRIPT_DIR!\data_pl\WALL-E\Music\DIALOG\08.sdx" "!GAME_DIR!\Music\DIALOG\08.sdx" "14899364"
if errorlevel 1 goto :COPY_ERROR

call :ENSURE_FILE "!SCRIPT_DIR!\data_pl\WALL-E\DATAS\LEGAL_8.DPC" "!GAME_DIR!\DATAS\LEGAL_8.DPC" "290816"
if errorlevel 1 goto :COPY_ERROR

echo.
echo ============================================================================
echo   HOTOVO^^! Nyni muzete hru spustit primo ze Steamu.
echo   GOTOWE^^! Mozesz teraz uruchomic gre bezposrednio ze Steam.
echo ============================================================================
echo.
echo   Zainstalowano: Polski (PL napisy, polska czcionka, PL dubbing i filmy).
echo   Oryginalne pliki EN zapisano w kopii zapasowej:
echo   !BACKUP_DIR!
echo.
pause
goto :MAIN_MENU

:: ============================================================================
:: 7. Obnoveni puvodni ANGLICTINY (Odinstalovat mod)
:: ============================================================================
:RESTORE_EN
cls
echo ============================================================================
echo   Obnovuji puvodni ANGLICTINU (Odinstalace modu)...
echo   Przywracanie oryginalnej wersji angielskiej (Odinstalowanie moda)...
echo ============================================================================
echo.

if not exist "!BACKUP_DIR!\backup_ok.flag" goto :NO_BACKUP

echo [1/2] Obnovuji puvodni anglicke soubory ze zalohy _EN_Backup...
robocopy "!BACKUP_DIR!\WALL-E" "!GAME_DIR!" /E /IS /IT /NFL /NDL /NJH /NJS /NP >nul
if errorlevel 8 goto :COPY_ERROR

echo [2/2] Uklizim pridane lokalizacni soubory a zalohu...
if exist "!GAME_DIR!\trtext\tt08.pc" del /f /q "!GAME_DIR!\trtext\tt08.pc" >nul 2>&1
if exist "!GAME_DIR!\trtext\tt11.pc" del /f /q "!GAME_DIR!\trtext\tt11.pc" >nul 2>&1
rmdir /s /q "!BACKUP_DIR!" >nul 2>&1

echo.
echo ============================================================================
echo   HOTOVO^^! Puvodni anglicka Steam verze byla uspesne obnovena.
echo   GOTOWE^^! Oryginalna angielska wersja Steam zostala przywrocona.
echo ============================================================================
echo.
pause
goto :MAIN_MENU

:NO_BACKUP
echo [^^!] Zaloha "_EN_Backup" nebyla nalezena^^!
echo [^^!] Nie znaleziono kopii zapasowej "_EN_Backup"^^!
echo.
echo     Pokud jste mod jeste neinstalovali, hra je jiz v puvodnim stavu.
echo     Puvodni soubory muzete kdykoliv obnovit i primo ve Steamu:
echo     Steam -^> WALL-E -^> Vlastnosti -^> Nainstalovane soubory -^> Overit integritu.
echo.
pause
goto :MAIN_MENU

:: ============================================================================
:: PODPROGRAMY (Subroutines)
:: ============================================================================

:BROWSE_FOLDER
set "USER_INPUT="
echo.
echo Oteviram okno pro vyber slozky / Otwieranie okna wyboru folderu...
for /f "usebackq delims=" %%D in (`powershell -NoProfile -STA -Command "Add-Type -AssemblyName System.Windows.Forms; $f = New-Object System.Windows.Forms.FolderBrowserDialog; $f.Description = 'Vyberte slozku hry WALL E (napr. ...\steamapps\common\WALL E)'; $f.ShowNewFolderButton = $false; if ($f.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) { Write-Output $f.SelectedPath }" 2^>nul`) do (
    set "USER_INPUT=%%D"
)
exit /b 0

:DO_BACKUP
if exist "!BACKUP_DIR!\backup_ok.flag" goto :BACKUP_EXISTS

echo [1/3] Zalohuji puvodni anglicke Steam soubory do "_EN_Backup" (muze trvat par sekund)...
if not exist "!BACKUP_DIR!\WALL-E\DATAS" mkdir "!BACKUP_DIR!\WALL-E\DATAS"

for %%F in ("LangDef.tsc" "initlib.tsc" "DATAS\FONTES.DPC") do (
    if exist "!GAME_DIR!\%%~F" (
        copy /y "!GAME_DIR!\%%~F" "!BACKUP_DIR!\WALL-E\%%~F" >nul
        if errorlevel 1 exit /b 1
    )
)

for %%V in (
    "1\01.bik" "1\10.bik" "1\10_CUT.bik"
    "2\02.bik" "2\11.bik"
    "3\12.bik" "3\12A.bik" "3\12B.bik" "3\12B_CUT.bik"
    "4\13.bik" "4\13A.bik" "4\13A_CUT.bik"
    "5\05.bik" "5\05A.bik" "5\05A_CUT.bik" "5\14.bik"
    "6\15.bik" "7\07.bik" "8\08.bik" "9\09.bik"
) do (
    if exist "!GAME_DIR!\VIDEOS\NTSC\%%~V" (
        for %%P in ("!BACKUP_DIR!\WALL-E\VIDEOS\NTSC\%%~V") do (
            if not exist "%%~dpP" mkdir "%%~dpP"
        )
        copy /y "!GAME_DIR!\VIDEOS\NTSC\%%~V" "!BACKUP_DIR!\WALL-E\VIDEOS\NTSC\%%~V" >nul
        if errorlevel 1 exit /b 1
    )
)

echo Backup created on %DATE% %TIME% > "!BACKUP_DIR!\backup_ok.flag"
if not exist "!BACKUP_DIR!\backup_ok.flag" exit /b 1
exit /b 0

:BACKUP_EXISTS
echo [1/3] Zaloha puvodnich anglickych souboru jiz existuje (_EN_Backup) - preskakuji.
exit /b 0

:INSTALL_COMMON
echo [2/3] Kopiruji cesko-polsky font (diakritika) a dabovana videa (~494 MB)...
copy /y "!SCRIPT_DIR!\data_common\WALL-E\initlib.tsc" "!GAME_DIR!\initlib.tsc" >nul
if errorlevel 1 exit /b 1

copy /y "!SCRIPT_DIR!\data_common\WALL-E\DATAS\FONTES.DPC" "!GAME_DIR!\DATAS\FONTES.DPC" >nul
if errorlevel 1 exit /b 1

robocopy "!SCRIPT_DIR!\data_common\WALL-E\VIDEOS" "!GAME_DIR!\VIDEOS" /E /NFL /NDL /NJH /NJS /NP >nul
if errorlevel 8 exit /b 1
exit /b 0

:ENSURE_FILE
set "EF_SRC=%~1"
set "EF_DST=%~2"
set "EF_SIZE=%~3"
if not exist "!EF_DST!" goto :ENSURE_COPY
for %%S in ("!EF_DST!") do set "EF_CUR=%%~zS"
if "!EF_CUR!"=="!EF_SIZE!" exit /b 0
:ENSURE_COPY
for %%D in ("!EF_DST!") do (
    if not exist "%%~dpD" mkdir "%%~dpD"
)
copy /y "!EF_SRC!" "!EF_DST!" >nul
exit /b %ERRORLEVEL%

:FIND_STEAM_GAME
set "STEAM_DIR="

:: Registry: HKCU\Software\Valve\Steam -> SteamPath
for /f "tokens=2,*" %%A in ('reg query "HKCU\Software\Valve\Steam" /v SteamPath 2^>nul ^| find /i "SteamPath"') do set "STEAM_DIR=%%B"
if defined STEAM_DIR (
    set "STEAM_DIR=!STEAM_DIR:/=\!"
    call :SCAN_STEAM_ROOT "!STEAM_DIR!"
    if defined GAME_DIR exit /b 0
)

:: Registry: HKLM\SOFTWARE\WOW6432Node\Valve\Steam -> InstallPath
set "STEAM_DIR="
for /f "tokens=2,*" %%A in ('reg query "HKLM\SOFTWARE\WOW6432Node\Valve\Steam" /v InstallPath 2^>nul ^| find /i "InstallPath"') do set "STEAM_DIR=%%B"
if defined STEAM_DIR (
    call :SCAN_STEAM_ROOT "!STEAM_DIR!"
    if defined GAME_DIR exit /b 0
)

:: Registry: HKLM\SOFTWARE\Valve\Steam -> InstallPath
set "STEAM_DIR="
for /f "tokens=2,*" %%A in ('reg query "HKLM\SOFTWARE\Valve\Steam" /v InstallPath 2^>nul ^| find /i "InstallPath"') do set "STEAM_DIR=%%B"
if defined STEAM_DIR (
    call :SCAN_STEAM_ROOT "!STEAM_DIR!"
    if defined GAME_DIR exit /b 0
)

:: Fallback bezne cesty (Common default paths)
call :SCAN_STEAM_ROOT "C:\Program Files (x86)\Steam"
if defined GAME_DIR exit /b 0
call :SCAN_STEAM_ROOT "C:\Program Files\Steam"
if defined GAME_DIR exit /b 0
call :SCAN_STEAM_ROOT "D:\Steam"
if defined GAME_DIR exit /b 0
call :SCAN_STEAM_ROOT "D:\SteamLibrary"
if defined GAME_DIR exit /b 0
call :SCAN_STEAM_ROOT "E:\Steam"
if defined GAME_DIR exit /b 0
call :SCAN_STEAM_ROOT "E:\SteamLibrary"
if defined GAME_DIR exit /b 0
exit /b 0

:SCAN_STEAM_ROOT
set "SROOT=%~1"
if not exist "!SROOT!" exit /b 0
if "!SROOT:~-1!"=="\" set "SROOT=!SROOT:~0,-1!"

:: 1) Hlavni Steam knihovna
call :CHECK_GAME_PATH "!SROOT!\steamapps\common\WALL E"
if defined GAME_DIR exit /b 0

:: 2) Vsechny dalsi Steam knihovny v libraryfolders.vdf
set "VDF_FILE=!SROOT!\steamapps\libraryfolders.vdf"
if not exist "!VDF_FILE!" exit /b 0

for /f "usebackq tokens=1,* delims=	 " %%A in (`findstr /r /c:":\\\\" "!VDF_FILE!" 2^>nul`) do (
    set "LIB_RAW=%%~B"
    if defined LIB_RAW (
        set "LIB_PATH=!LIB_RAW:\\=\!"
        call :CHECK_GAME_PATH "!LIB_PATH!\steamapps\common\WALL E"
        if defined GAME_DIR exit /b 0
    )
)
exit /b 0

:CHECK_GAME_PATH
set "CAND=%~1"
set "CAND=!CAND:"=!"
if not defined CAND exit /b 1
if "!CAND:~-1!"=="\" set "CAND=!CAND:~0,-1!"

if exist "!CAND!\WALL-E\WALL-E.exe" (
    set "GAME_ROOT=!CAND!"
    set "GAME_DIR=!CAND!\WALL-E"
    exit /b 0
)
if exist "!CAND!\WALL-E.exe" (
    set "GAME_DIR=!CAND!"
    for %%I in ("!CAND!\..") do set "GAME_ROOT=%%~fI"
    exit /b 0
)
exit /b 1

:MISSING_FILES
cls
echo ============================================================================
echo   CHYBA / BLAD / ERROR - Chybi datove soubory^^!
echo ============================================================================
echo.
echo [CZ] Nebyly nalezeny slozky data_cz, data_pl nebo data_common^^!
echo      Pravdepodobne jste spustili INSTALACE.bat primo UVNITR ZIP archivu.
echo      Nejprve cely ZIP archiv ROZBALTE do bezne slozky a pak spustte INSTALACE.bat.
echo.
echo [PL] Nie znaleziono folderow data_cz, data_pl lub data_common^^!
echo      Najpierw ROZPAKUJ caly plik ZIP do zwyklego folderu, a dopiero potem
echo      uruchom INSTALACE.bat.
echo.
echo [EN] Missing data_cz, data_pl, or data_common folders^^!
echo      Please EXTRACT the entire ZIP archive first, then run INSTALACE.bat.
echo.
pause
goto :END_EXIT

:COPY_ERROR
echo.
echo ============================================================================
echo   CHYBA PRI KOPIROVANI / BLAD KOPIOWANIA / COPY ERROR
echo ============================================================================
echo.
echo [CZ] Pri kopirovani souboru doslo k chybe.
echo      Zkontrolujte, zda mate dostatek mista na disku (alespon 600 MB),
echo      zda neni hra spustena, a zkuste spustit INSTALACE.bat jako spravce.
echo.
echo [PL] Wystapil blad podczas kopiowania plikow.
echo      Sprawdz wolne miejsce na dysku (min. 600 MB), zamknij gre i uruchom
echo      INSTALACE.bat jako administrator.
echo.
pause
goto :MAIN_MENU

:END_EXIT
endlocal
exit /b 0
