@echo off
REM Ejecutar Mercenarios en modo bajo consumo (2GB RAM, sin GPU)
REM Usa el Godot incluido en la carpeta si existe; si no, usa "godot" del PATH.
set GODOT=%~dp0Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64.exe
if not exist "%GODOT%" set GODOT=godot
"%GODOT%" --path "%~dp0" --display-driver windows --rendering-driver opengl3 --rendering-method gl_compatibility --max-fps 30 --resolution 1024x576 %*
