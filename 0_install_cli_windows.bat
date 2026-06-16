@echo off
echo ==============================================
echo CAI DAT SUPABASE CLI CHO WINDOWS
echo ==============================================
echo Dang tai va cai dat Scoop (Trinh quan ly goi cua Windows)...
powershell -Command "Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force"
powershell -Command "Invoke-RestMethod -Uri https://get.scoop.sh | Invoke-Expression"

echo.
echo Dang them Supabase bucket va cai dat Supabase CLI...
powershell -Command "scoop bucket add supabase https://github.com/supabase/scoop-bucket.git"
powershell -Command "scoop install supabase"

echo.
echo ==============================================
echo Cai dat hoan tat! 
echo Vui long DONG CUA SO NAY, sau do chay tiep file 1_setup_supabase.bat
echo ==============================================
pause
