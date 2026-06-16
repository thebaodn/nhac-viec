@echo off
chcp 65001 >nul
echo ==============================================
echo KHOI DONG THU KY AO (AI SECRETARY)
echo ==============================================
echo.

echo Kiem tra ket noi voi NotebookLM...
call uv run notebooklm auth check --test
if errorlevel 1 (
    echo.
    echo [CANH BAO] Ban chua dang nhap NotebookLM hoac phien da het han.
    echo He thong dang mo trinh duyet de ban dang nhap...
    call uv run notebooklm login
)

echo.
echo ==============================================
echo THU KY AO DA SAN SANG! 
echo Cua so nay se treo lien tuc de canh gio bao cao cho ban.
echo Vui long KHONG TAT cua so nay. Hay thu nho (Minimize) no xuong Taskbar.
echo ==============================================
call uv run --with supabase --with schedule --with python-dotenv --with requests python src/notebooklm_scheduler.py
pause
