@echo off
rem DESAIN FINAL untuk CorelDRAW - pelepas (uninstall). Klik dua kali, lalu setujui izin administrator (Yes).
if exist "%~dp0alat\hapus.ps1" goto ada
echo.
echo  ZIP BELUM DIEKSTRAK.
echo  Berkas ini dibuka langsung dari dalam zip, jadi berkas lainnya tidak ikut.
echo  1. Tutup jendela ini.
echo  2. Klik kanan zip DesainFinal-CorelDRAW ^> Extract All (Ekstrak Semua) ^> Extract.
echo  3. Buka folder hasil ekstrak, lalu klik dua kali HAPUS.cmd di sana.
echo.
pause
exit /b 1
:ada
net session >nul 2>&1
if not errorlevel 1 goto admin
set "DF_CMD=%~f0"
powershell -NoProfile -Command "Start-Process -FilePath $env:DF_CMD -Verb RunAs"
exit /b
:admin
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0alat\hapus.ps1"
echo.
pause
