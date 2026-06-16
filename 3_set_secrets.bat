@echo off
echo ==============================================
echo CAI DAT BIEN MOI TRUONG (SECRETS) CHO SUPABASE
echo ==============================================
echo.
echo De Edge Functions hoat dong, ban can cung cap API Key.
echo (Neu ban da cai dat tren web roi thi co the an Enter de bo qua)
echo.

set /p BOT_TOKEN="Hay nhan chuot phai de Paste TELEGRAM_BOT_TOKEN cua ban vao day (An Enter de bo qua): "
if not "%BOT_TOKEN%"=="" (
    echo Dang cai dat TELEGRAM_BOT_TOKEN len Cloud...
    call supabase secrets set TELEGRAM_BOT_TOKEN="%BOT_TOKEN%"
)
echo.

set /p OPENAI_KEY="Hay nhan chuot phai de Paste OPENAI_API_KEY cua ban vao day (An Enter de bo qua): "
if not "%OPENAI_KEY%"=="" (
    echo Dang cai dat OPENAI_API_KEY len Cloud...
    call supabase secrets set OPENAI_API_KEY="%OPENAI_KEY%"
)

echo.
echo ==============================================
echo DA HOAN TAT CAI DAT SECRETS!
echo ==============================================
pause
