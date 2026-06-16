@echo off
chcp 65001 >nul
echo ==============================================
echo DANG NHAP NOTEBOOKLM
echo ==============================================
echo.
echo 1. Dang cai dat trinh duyet phu tro (Playwright Chromium)...
echo (Buoc nay co the mat 1-2 phut, vui long cho de tai khoang 150MB)
call uv run playwright install chromium

echo.
echo 2. Dang mo trinh duyet de ban dang nhap tai khoan Google...
echo Vui long dang nhap de cap quyen cho Thu ky ao.
call uv run notebooklm login

echo.
echo ==============================================
echo 3. Kiem tra lai ket noi...
call uv run notebooklm auth check --test
echo ==============================================
echo Neu khong con bao loi mau do, ban co the dong cua so nay 
echo va chay lai file 5_start_ai_secretary.bat!
pause
