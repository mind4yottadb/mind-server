echo off
if [%1]==[] goto :noparam

docker exec -it %1 bash
exit

:noparam
docker exec -it mind bash
