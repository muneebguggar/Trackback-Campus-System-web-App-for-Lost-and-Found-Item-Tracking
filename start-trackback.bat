@echo off
setlocal EnableExtensions
 title Trackback Campus - Launcher
set "ROOT=%~dp0"
set "BACKEND=%ROOT%backend"
set "VENV=%BACKEND%\.venv"
set "PYTHON=%VENV%\Scripts\python.exe"

cd /d "%ROOT%"
echo.
echo ==============================================
echo          TRACKBACK CAMPUS - STARTUP
echo ==============================================
echo.

where py >nul 2>nul
if errorlevel 1 (
  echo ERROR: Python Launcher ^(py^) was not found.
  echo Install Python 3.10 or newer and enable the Python Launcher.
  pause
  exit /b 1
)

if not exist "%PYTHON%" (
  echo [1/6] Creating isolated Python environment...
  py -3 -m venv "%VENV%"
  if errorlevel 1 goto :python_error
)

if not exist "%PYTHON%" goto :python_error

echo [2/6] Installing backend dependencies into the project environment...
"%PYTHON%" -m pip install --upgrade pip
if errorlevel 1 goto :pip_error
"%PYTHON%" -m pip install -r "%BACKEND%\requirements.txt"
if errorlevel 1 goto :pip_error

echo [3/6] Checking Django configuration and preparing database...
cd /d "%BACKEND%"
"%PYTHON%" manage.py check
if errorlevel 1 goto :django_error
"%PYTHON%" manage.py makemigrations core
if errorlevel 1 goto :django_error
"%PYTHON%" manage.py migrate
if errorlevel 1 goto :django_error

"%PYTHON%" manage.py shell -c "from django.contrib.auth import get_user_model; import sys; sys.exit(0 if get_user_model().objects.filter(is_superuser=True).exists() else 1)"
if errorlevel 1 (
  echo.
  echo [4/6] No Django administrator exists. Create one now.
  "%PYTHON%" manage.py createsuperuser
  if errorlevel 1 (
    echo WARNING: Admin creation was not completed. You can run createsuperuser later.
  )
) else (
  echo [4/6] Existing Django administrator found.
)

cd /d "%ROOT%"
if not exist "node_modules\vite\bin\vite.js" (
  echo [5/6] Installing frontend dependencies...
  call npm install
  if errorlevel 1 goto :npm_error
) else (
  echo [5/6] Frontend dependencies already installed.
)

echo [6/6] Starting Django API and Vite frontend...
start "Trackback Django API" /D "%BACKEND%" "%PYTHON%" manage.py runserver 127.0.0.1:8000
call npm run dev
if errorlevel 1 goto :npm_error
exit /b 0

:python_error
echo ERROR: Could not create or locate the project's Python virtual environment.
echo Install Python 3.10+ and ensure the Python Launcher is available.
pause
exit /b 1

:pip_error
echo ERROR: Backend dependencies could not be installed.
echo Check your internet connection, then run this launcher again.
pause
exit /b 1

:django_error
echo ERROR: Django check or database migration failed. No servers were started.
pause
exit /b 1

:npm_error
echo ERROR: Frontend dependency installation or startup failed.
echo Check Node.js/npm and your internet connection.
pause
exit /b 1
