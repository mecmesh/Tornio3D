@echo off
rem Crea sul Desktop il collegamento "Tornio 3D" con l'icona del simulatore.
rem Il file va lasciato nella stessa cartella di Tornio3D.html e Tornio3D.ico.
setlocal
set "DIR=%~dp0"
if not exist "%DIR%Tornio3D.html" (
  echo Non trovo Tornio3D.html in questa cartella.
  pause
  exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -Command "$d=[Environment]::GetFolderPath('Desktop'); $s=(New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path $d 'Tornio 3D.lnk')); $s.TargetPath=$env:DIR + 'Tornio3D.html'; $s.IconLocation=$env:DIR + 'Tornio3D.ico,0'; $s.WorkingDirectory=$env:DIR; $s.Description='Simulatore di tornio parallelo 3D - ISI Garfagnana'; $s.Save()"
if errorlevel 1 (
  echo Non sono riuscito a creare il collegamento.
) else (
  echo Fatto: sul Desktop c'e' il collegamento "Tornio 3D".
)
pause
