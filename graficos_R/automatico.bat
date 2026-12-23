@echo off
setlocal EnableExtensions
chcp 65001 >nul
rem ============================================================================
rem  MODO AUTOMATICO do CINABRO: arraste um Excel (ou CSV, ou uma pasta) para este arquivo, ou de dois cliques e escolha.
rem  Ele gera o relatorio pronto (dashboard, imagens, projetos) numa pasta ao lado do arquivo e abre o dashboard.
rem  Procura o R sozinho, do mesmo jeito que o abrir_app.bat (e usa o mesmo caminho_do_R.txt).
rem ============================================================================
pushd "%~dp0"
if not exist "auto_cli.R" (
  echo Nao achei o auto_cli.R aqui. Extraia o ZIP INTEIRO e rode este arquivo de dentro da pasta extraida.
  pause
  exit /b 1
)
set "RS="
if exist "caminho_do_R.txt" set /p RS=<"caminho_do_R.txt"
if defined RS if not exist "%RS%" set "RS="
if not defined RS for /f "delims=" %%p in ('where Rscript 2^>nul') do if not defined RS set "RS=%%p"
if not defined RS call :registro HKCU
if not defined RS call :registro HKLM
if not defined RS call :pasta "%ProgramFiles%\R"
if not defined RS call :pasta "%ProgramW6432%\R"
if not defined RS call :pasta "%LOCALAPPDATA%\Programs\R"
if not defined RS call :pasta "%USERPROFILE%\R"
if not defined RS call :pasta "C:\R"
if not defined RS (
  echo Nao encontrei o R. Abra antes o Cinabro uma vez pelo abrir_app.bat (ele pergunta onde esta o R e guarda a resposta).
  pause
  exit /b 1
)
set "ARQ=%~1"
if not defined ARQ (
  for /f "delims=" %%f in ('powershell -NoProfile -Command "Add-Type -AssemblyName System.Windows.Forms; $d=New-Object System.Windows.Forms.OpenFileDialog; $d.Title='Escolha o Excel (ou CSV) com os dados'; $d.Filter='Excel e CSV|*.xlsx;*.xlsm;*.xls;*.csv'; if($d.ShowDialog() -eq 'OK'){$d.FileName}"') do set "ARQ=%%f"
)
if not defined ARQ (
  echo Nenhum arquivo escolhido.
  pause
  exit /b 1
)
echo.
echo Gerando o relatorio de: %ARQ%
echo (na primeira vez o Cinabro instala os pacotes que faltam; precisa de internet)
if exist "app_shiny\.ultimo_relatorio" del "app_shiny\.ultimo_relatorio"
"%RS%" -e "source('app_shiny/pacotes.R', encoding='UTF-8'); if (!garantir_pacotes()) quit(status = 1)"
if errorlevel 1 ( pause & exit /b 1 )
"%RS%" auto_cli.R "%ARQ%" %2 %3 %4 %5 %6 %7 %8 %9
if errorlevel 1 (
  echo.
  echo Algo nao saiu como esperado (veja as mensagens acima).
  pause
  exit /b 1
)
if not exist "app_shiny\.ultimo_relatorio" exit /b 0
set /p PASTA=<"app_shiny\.ultimo_relatorio"
start "" "%PASTA%\dashboard.html"
start "" "%PASTA%"
exit /b 0

:registro
for /f "tokens=2,*" %%a in ('reg query "%~1\Software\R-core\R" /v InstallPath 2^>nul ^| find "InstallPath"') do if exist "%%b\bin\Rscript.exe" set "RS=%%b\bin\Rscript.exe"
exit /b 0

:pasta
for /d %%d in ("%~1\R-*") do if exist "%%d\bin\Rscript.exe" set "RS=%%d\bin\Rscript.exe"
exit /b 0
