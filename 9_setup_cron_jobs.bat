@echo off
chcp 65001 >nul
echo ==============================================
echo CAI DAT DONG HO HEN GIO (CRON JOBS)
echo ==============================================
echo.
echo Dang tu dong day lenh SQL len Supabase Cloud...
call supabase db push
echo.
echo ==============================================
echo HOAN TAT! Cac moc thoi gian da duoc cai dat vao Database!
echo Bay gio ban co the hoan toan tat may tinh va yen tam.
echo ==============================================
pause
