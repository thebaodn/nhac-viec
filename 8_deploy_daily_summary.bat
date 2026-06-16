@echo off
chcp 65001 >nul
echo ==============================================
echo DEPLOY HAM BAO CAO HANG NGAY LEN CLOUD
echo ==============================================
echo.
echo Dang day Ham daily-summary len Supabase...
call supabase functions deploy daily-summary --no-verify-jwt
echo.
echo ==============================================
echo HOAN TAT DEPLOY! 
echo Bay gio ban hay mo file setup_cron_jobs.sql
echo va copy noi dung vao Supabase SQL Editor de chay nhe.
echo ==============================================
pause
