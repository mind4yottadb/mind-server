REM first param is container name (optional, defaults to mind)
REM second param is port name (optional, defaults to 10000)

echo off

if [%1]==[] goto :noparam

set CONTAINER_NAME=%1%

if  [%2]==[] (set HOST_PORT=10000) else (set HOST_PORT=%2)

docker compose up --force-recreate --detach --build
exit

:noparam
set CONTAINER_NAME=mind
set HOST_PORT=10000
docker compose up --force-recreate --detach --build
