@echo off
setlocal
set VERSION=8.9
if not defined GRADLE_USER_HOME set GRADLE_USER_HOME=%USERPROFILE%\.gradle
set DIST_DIR=%GRADLE_USER_HOME%\paperlite-gradle\gradle-%VERSION%
set GRADLE_BIN=%DIST_DIR%\bin\gradle.bat
if not exist "%GRADLE_BIN%" (
  if not exist "%GRADLE_USER_HOME%\paperlite-gradle" mkdir "%GRADLE_USER_HOME%\paperlite-gradle"
  echo Downloading Gradle %VERSION%...
  powershell -NoProfile -ExecutionPolicy Bypass -Command "$u='https://services.gradle.org/distributions/gradle-%VERSION%-bin.zip'; $z='%GRADLE_USER_HOME%\paperlite-gradle\gradle-%VERSION%-bin.zip'; Invoke-WebRequest -Uri $u -OutFile $z; Expand-Archive -Force $z '%GRADLE_USER_HOME%\paperlite-gradle'"
  if errorlevel 1 exit /b 1
)
call "%GRADLE_BIN%" %*
endlocal
