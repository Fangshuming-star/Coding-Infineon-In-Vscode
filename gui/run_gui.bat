@echo off
rem Launch the Infineon AURIX GUI with the same Python that is on PATH.
setlocal
cd /d "%~dp0"
python "%~dp0infineon_gui.py" %*
if errorlevel 1 pause
