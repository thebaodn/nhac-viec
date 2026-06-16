@echo off
chcp 65001 >nul
echo ==============================================
echo CAI DAT PLAYWRIGHT VA DANG NHAP LAI
echo ==============================================

echo 1. Dang xoa file cookie cu bi loi...
del /F /Q "%USERPROFILE%\.notebooklm\profiles\default\storage_state.json" 2>nul

echo.
echo 2. Dang cai dat trinh duyet Playwright (khoang 150MB)...
echo Vui long doi vai phut de he thong tai trinh duyet ve nhe.
call uv sync --extra browser
call uv run playwright install chromium

echo.
echo 3. Dang mo trinh duyet trang tinh...
echo Vui long dang nhap lai tai khoan Google cua ban.
call uv run notebooklm login

echo.
echo 4. Kiem tra lai ket noi...
call uv run notebooklm auth check --test
echo ==============================================
pause
