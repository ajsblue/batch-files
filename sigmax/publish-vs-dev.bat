@echo off
setlocal

echo Create a TCP tunnel to expose the Visual Studio development webservice to the world

rem set /p cport="Enter port on which WebService is running: http://localhost:"
rem set /p sport="Enter different port to make available (>1024): "
rem set sport=%cport%

echo Tunnelling from 0.0.0.0:%sport% to 127.0.0.1:%cport%
C:\Utils\tcptunnel\tcptunnel --bind-address=0.0.0.0 --local-port=%sport% --remote-host=127.0.0.1 --remote-port=%cport% --stay-alive
rem C:\Utils\tcptunnel\tcptunnel --bind-address=0.0.0.0 --local-port=%cport% --remote-host=127.0.0.1 --remote-port=%sport% --stay-alive
