@echo off
echo ==============================================
echo FIX LOI TELEGRAM WEBHOOK (TAT XAC THUC JWT)
echo ==============================================
echo Dang fix loi va deploy lai ham task-handler...
call supabase functions deploy task-handler --no-verify-jwt
echo.
echo ==============================================
echo HOAN TAT! Ban hay mo Telegram va chat lai thu voi Bot nhe!
echo ==============================================
pause
