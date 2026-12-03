@echo off
setlocal
rem Drop into the Alpine Linux container (Rust toolchain) with %cd%\main mounted at /main.
rem Usage: run.bat                -> interactive shell
rem        run.bat cargo build    -> run one command and exit
rem
rem Requires Docker Desktop. Works from cmd.exe and PowerShell (run it as .\run.bat).

set IMAGE=rust-learning

docker build -q -t %IMAGE% . >nul
if errorlevel 1 exit /b 1

rem Only request a pseudo-TTY when run with no extra args (plain interactive shell).
rem Non-interactive invocations (with a command to run) skip -t.
if "%~1"=="" (
  set TTY_FLAGS=-it
) else (
  set TTY_FLAGS=-i
)

docker run --rm %TTY_FLAGS% ^
  --cap-add=SYS_PTRACE ^
  -v "%cd%:/main" ^
  %IMAGE% %*

endlocal
