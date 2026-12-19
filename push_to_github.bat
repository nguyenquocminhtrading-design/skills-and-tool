@echo off
setlocal EnableExtensions EnableDelayedExpansion
chcp 65001 >nul

for %%I in ("%CD%") do set "repo_name=%%~nxI"
set "repo_url=%repo_name: =-%"
set "expected_origin=https://github.com/nguyenquocminhtrading-design/%repo_url%.git"

set /p msg="Nhap noi dung commit (neu bo trong se la 'update'): "
if "%msg%"=="" set "msg=update"

git rev-parse --is-inside-work-tree >nul 2>&1
if errorlevel 1 (
  echo [ERROR] Thu muc hien tai khong phai Git repository.
  exit /b 1
)

set "temp_git_root=%TEMP%\skills-and-tool-flat-%RANDOM%-%RANDOM%"
mkdir "%temp_git_root%" >nul 2>&1
if errorlevel 1 (
  echo [ERROR] Khong the tao thu muc tam.
  exit /b 1
)

echo [1/5] Kiem tra va xoa gitlink khoi index...
set "flattened=0"

git ls-files -s -- agent-skills | findstr /b "160000 " >nul
if not errorlevel 1 (
  git rm --cached -f -- agent-skills
  if errorlevel 1 goto :fail
  set "flattened=1"
)

git ls-files -s -- awesome-agent-skills | findstr /b "160000 " >nul
if not errorlevel 1 (
  git rm --cached -f -- awesome-agent-skills
  if errorlevel 1 goto :fail
  set "flattened=1"
)

git ls-files -s -- ponytail | findstr /b "160000 " >nul
if not errorlevel 1 (
  git rm --cached -f -- ponytail
  if errorlevel 1 goto :fail
  set "flattened=1"
)

git ls-files -s -- web-design-hub/figma-to-code/sd-transforms | findstr /b "160000 " >nul
if not errorlevel 1 (
  git rm --cached -f -- web-design-hub/figma-to-code/sd-transforms
  if errorlevel 1 goto :fail
  set "flattened=1"
)

echo [2/5] Tam thoi di chuyen .git cua nested repositories...
set "moved_agent_skills=0"
set "moved_awesome_skills=0"
set "moved_ponytail=0"

if "%flattened%"=="1" if exist "agent-skills\agent-skills\.git" (
  powershell.exe -NoProfile -Command "Move-Item -LiteralPath 'agent-skills\agent-skills\.git' -Destination '%temp_git_root%\agent-skills.git' -Force"
  if errorlevel 1 goto :fail
  set "moved_agent_skills=1"
)

if "%flattened%"=="1" if exist "awesome-agent-skills\awesome-agent-skills\.git" (
  powershell.exe -NoProfile -Command "Move-Item -LiteralPath 'awesome-agent-skills\awesome-agent-skills\.git' -Destination '%temp_git_root%\awesome-agent-skills.git' -Force"
  if errorlevel 1 goto :fail
  set "moved_awesome_skills=1"
)

if "%flattened%"=="1" if exist "ponytail\ponytail\.git" (
  powershell.exe -NoProfile -Command "Move-Item -LiteralPath 'ponytail\ponytail\.git' -Destination '%temp_git_root%\ponytail.git' -Force"
  if errorlevel 1 goto :fail
  set "moved_ponytail=1"
)

echo [3/5] Add toan bo source files vao superproject...
git add -A
if errorlevel 1 goto :fail

if "%flattened%"=="1" (
  echo [4/5] Khoi phuc nested repository metadata...
  call :restore_nested_git
  if errorlevel 1 goto :fail
) else (
  echo [4/5] Khong co gitlink moi can flatten.
)

git diff --cached --quiet
if errorlevel 1 goto :commit

echo [INFO] Khong co thay doi moi. Su dung commit hien tai.
goto :remote

:commit
git commit -m "%msg%"
if errorlevel 1 goto :fail

:remote

git branch -M main
if errorlevel 1 goto :fail

git remote get-url origin >nul 2>&1
if errorlevel 1 (
  echo [INFO] Origin chua ton tai. Tao GitHub repo va gan origin...
  gh repo create "%repo_url%" --private --source=. --remote=origin
  if errorlevel 1 (
    git remote add origin "%expected_origin%"
    if errorlevel 1 goto :fail
  )
) else (
  for /f "delims=" %%U in ('git remote get-url origin') do set "current_origin=%%U"
  if /I not "!current_origin!"=="%expected_origin%" (
    echo [WARN] Origin hien tai: !current_origin!
    set /p confirm_remote="Doi origin sang %expected_origin%? Nhap yes de xac nhan: "
    if /I not "!confirm_remote!"=="yes" (
      echo [ERROR] Khong doi origin. Dung lai.
      exit /b 1
    )
    git remote set-url origin "%expected_origin%"
    if errorlevel 1 goto :fail
  )
)

set /p confirm_push="Ban chac chan muon push main len GitHub? Nhap yes de xac nhan: "
if /I not "%confirm_push%"=="yes" (
  echo [ERROR] Khong push. Dung lai.
  exit /b 1
)

echo [5/5] Push toan bo source len GitHub...
git push -u origin main
if errorlevel 1 goto :fail

echo [PASS] Da push toan bo source len GitHub.
call :cleanup_temp
exit /b 0

:restore_nested_git
if "%moved_agent_skills%"=="1" (
  powershell.exe -NoProfile -Command "Move-Item -LiteralPath '%temp_git_root%\agent-skills.git' -Destination 'agent-skills\agent-skills\.git' -Force"
  if errorlevel 1 exit /b 1
)
if "%moved_awesome_skills%"=="1" (
  powershell.exe -NoProfile -Command "Move-Item -LiteralPath '%temp_git_root%\awesome-agent-skills.git' -Destination 'awesome-agent-skills\awesome-agent-skills\.git' -Force"
  if errorlevel 1 exit /b 1
)
if "%moved_ponytail%"=="1" (
  powershell.exe -NoProfile -Command "Move-Item -LiteralPath '%temp_git_root%\ponytail.git' -Destination 'ponytail\ponytail\.git' -Force"
  if errorlevel 1 exit /b 1
)
exit /b 0

:cleanup_temp
if exist "%temp_git_root%" rmdir "%temp_git_root%" >nul 2>&1
exit /b 0

:fail
echo [ERROR] Push that bai. Khoi phuc nested repository metadata...
if "%flattened%"=="1" call :restore_nested_git
call :cleanup_temp
exit /b 1
