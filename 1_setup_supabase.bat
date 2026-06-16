@echo off
echo ==============================================
echo CAI DAT SUPABASE LOCAL - HE THONG NHAC VIEC
echo ==============================================
echo Dang mo trinh duyet Coc Coc de ban dang nhap Gmail va Supabase...
set COCCOC="%LocalAppData%\CocCoc\Browser\Application\browser.exe"
if exist %COCCOC% (
    start "" %COCCOC% "https://mail.google.com"
    start "" %COCCOC% "https://supabase.com/dashboard"
) else (
    start "" "https://mail.google.com"
    start "" "https://supabase.com/dashboard"
)
echo.
echo Yeu cau: Da cai dat Node.js va Docker Desktop (dang chay)
echo.

echo Buoc 1: Khoi tao du an Supabase (neu chua co)...
call supabase init

echo.
echo Buoc 2: Khoi dong Supabase stack o local (Can Docker)...
call supabase start

echo.
echo ==============================================
echo Da cai dat xong! 
echo Ban co the xem Supabase Studio tai: http://localhost:54323
echo Edge functions cua ban da san sang o local.
echo ==============================================
pause
