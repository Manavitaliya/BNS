@echo off
setlocal
where flutter >nul 2>nul
if errorlevel 1 (
  echo Flutter was not found. Install Flutter and add its bin folder to PATH.
  pause
  exit /b 1
)
if not exist android (
  echo Creating the Android platform files...
  if exist _android_template rmdir /s /q _android_template
  call flutter create --platforms=android --project-name bns_mobile --org com.example _android_template
  if errorlevel 1 goto failed
  xcopy _android_template\android android /E /I /Y >nul
  if errorlevel 1 goto failed
  rmdir /s /q _android_template
)
call flutter pub get
if errorlevel 1 goto failed
call flutter build apk --release
if errorlevel 1 goto failed
echo.
echo APK created at build\app\outputs\flutter-apk\app-release.apk
pause
exit /b 0
:failed
echo Build failed. Review the error shown above and run flutter doctor.
pause
exit /b 1
