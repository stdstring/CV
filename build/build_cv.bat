@echo off
chcp 65001 >nul
setlocal

set "BUILD_DIR=%~dp0"
for %%I in ("%BUILD_DIR%..") do set "ROOT_DIR=%%~fI"

set "IMAGE_NAME=md2pdf-alpine"
set "FONT_SIZE=10pt"

echo [1/5] Remove old PDF-files...
if exist "%ROOT_DIR%\cv_rus.pdf" (
    del /f /q "%ROOT_DIR%\cv_rus.pdf"
    if errorlevel 1 (
        echo ERROR: can't remove cv_rus.pdf.
        exit /b 1
    )
)
if exist "%ROOT_DIR%\cv_eng.pdf" (
    del /f /q "%ROOT_DIR%\cv_eng.pdf"
    if errorlevel 1 (
        echo ERROR: can't remove cv_eng.pdf.
        exit /b 1
    )
)

echo [2/5] Build of Docker image %IMAGE_NAME%...
docker build -t "%IMAGE_NAME%" "%BUILD_DIR%."
if errorlevel 1 (
    echo ERROR: can't build Docker image.
    exit /b 1
)

echo [3/5] Generate cv_rus.pdf...
docker run --rm -v "%ROOT_DIR%:/data" "%IMAGE_NAME%" cv_rus.md cv_rus.pdf %FONT_SIZE%
if errorlevel 1 (
    echo ERROR: can't generate cv_rus.pdf.
    exit /b 1
)

echo [4/5] Generate cv_eng.pdf...
docker run --rm -v "%ROOT_DIR%:/data" "%IMAGE_NAME%" cv_eng.md cv_eng.pdf %FONT_SIZE%
if errorlevel 1 (
    echo ERROR: can't generate cv_eng.pdf.
    exit /b 1
)

echo [5/5] Remove used Docker image %IMAGE_NAME%...
docker rmi "%IMAGE_NAME%"
if errorlevel 1 (
    echo ERROR: can't renove used Docker image %IMAGE_NAME%.
    exit /b 1
)

echo.
echo Work complete.
endlocal
