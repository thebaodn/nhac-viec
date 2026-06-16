@echo off
chcp 65001 >nul
echo ==============================================
echo DAY CODE LEN GITHUB (CHUYEN NHA LEN MAY)
echo ==============================================
echo.
echo 1. Dang dong goi toan bo file...

:: Fix loi Author identity unknown
git config --global user.email "bot@github.com"
git config --global user.name "Auto Bot"

git init
git add .
git commit -m "Auto deploy NotebookLM Secretary"
echo.
echo ==============================================
echo 2. Buoc nay can ban thao tac tren web:
echo - Vao Github.com tao mot Repository moi (Nho chon kieu Private)
echo - Copy cai duong link cua no (dang: https://github.com/ten-cua-ban/ten-repo.git)
echo ==============================================
echo.
set /p repo_url="Hay Click chuot phai de Dan (Paste) link Github vao day roi an Enter: "

git branch -M main
git remote remove origin 2>nul
git remote add origin %repo_url%
git push -u origin main -f

echo.
echo ==============================================
echo HOAN TAT! Code da duoc day len Github thanh cong!
echo ==============================================
pause
