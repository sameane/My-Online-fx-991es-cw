@echo off
setlocal EnableExtensions

cd /d "%~dp0"
if errorlevel 1 (
    echo Error: Could not open the project folder.
    pause
    exit /b 1
)

where node.exe >nul 2>nul
if errorlevel 1 (
    echo Node.js is not installed or is not available in PATH.
    echo Install Node.js, then run this file again.
    pause
    exit /b 1
)

where npm.cmd >nul 2>nul
if errorlevel 1 (
    echo npm is not available. Reinstall Node.js with npm included.
    pause
    exit /b 1
)

if not exist "package.json" (
    echo Error: package.json was not found in the project folder.
    pause
    exit /b 1
)

echo Installing project dependencies...
call npm.cmd install --no-package-lock
if errorlevel 1 (
    echo Error: Dependency installation failed.
    pause
    exit /b 1
)

set "PORT=3000"
:FINDPORT
netstat -ano -p tcp | findstr /r /c:":%PORT% .*LISTENING" >nul
if not errorlevel 1 (
    set /a PORT+=1
    goto FINDPORT
)

echo Starting the development server on port %PORT%...
start "Casio Calculator Development Server" /D "%~dp0" cmd /k "npm.cmd run dev"

echo Waiting for the server to start...
powershell -NoProfile -Command "$port = %PORT%; $deadline = (Get-Date).AddSeconds(30); do { $client = New-Object System.Net.Sockets.TcpClient; try { $client.Connect('127.0.0.1', $port); $client.Close(); exit 0 } catch { $client.Close(); Start-Sleep -Milliseconds 500 } } while ((Get-Date) -lt $deadline); exit 1"
if errorlevel 1 (
    echo Error: The server did not start within 30 seconds.
    echo Check the development server window for details.
    pause
    exit /b 1
)

echo Opening http://localhost:%PORT%/
start "" "http://localhost:%PORT%/"
echo The project is running. Keep the server window open.
pause
