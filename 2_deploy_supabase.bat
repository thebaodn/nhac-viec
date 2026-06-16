@echo off
echo ==============================================
echo DEPLOY LEN SUPABASE PROJECT (REMOTE)
echo ==============================================
echo Dang mo Coc Coc de ban lay Project ID...
set COCCOC="%LocalAppData%\CocCoc\Browser\Application\browser.exe"
if exist %COCCOC% (
    start "" %COCCOC% "https://supabase.com/dashboard/projects"
) else (
    start "" "https://supabase.com/dashboard/projects"
)
echo.

echo ==============================================
echo BUOC 1: DANG NHAP
echo ==============================================
echo Chay lenh login (Neu trinh duyet hien ra, hay bam Approve/Chap nhan)
call supabase login
echo.

echo ==============================================
echo BUOC 2: NHAP PROJECT ID DE DEPLOY
echo ==============================================
echo Vi du Project ID cua ban la: iwsqyurnesedmzbfvlsn hoac fqighxeyxllgwmlccetq
set /p PROJECT_REF="Hay copy va dan Project ID cua ban vao day, sau do an Enter: "

echo.
echo Dang lien ket voi project %PROJECT_REF%...
call supabase link --project-ref %PROJECT_REF%

echo.
echo Dang day cau truc Database (Tables, pgvector) len Cloud...
call supabase db push

echo.
echo Dang day cac Edge Functions (Code logic) len Cloud...
call supabase functions deploy task-handler
call supabase functions deploy reminder-runner
call supabase functions deploy doc-embedder

echo.
echo ==============================================
echo DEPLOY HOAN TAT! 
echo Bay gio ban co the F5 (tai lai) trang Supabase de xem Tables va Functions nhe.
echo ==============================================
pause
