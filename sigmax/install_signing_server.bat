@echo off
rem create directories
md "C:\Test_IIS_Sites\Sigmax.PT.PaxSigningServer\STS"
md "C:\Test_IIS_Sites\Sigmax.PT.PaxSigningServer\API"
md "C:\Test_IIS_Sites\Sigmax.PT.PaxSigningServer\Frontend"
md "C:\Test_IIS_Sites\Sigmax.PT.PaxSigningServer\data"
md "C:\Test_IIS_Sites\Sigmax.PT.PaxSigningServer\Plugins"

rem create sites
appcmd add site /name:Sigmax.PT.PaxSigningServer.STS /bindings:http://*:80 /physicalpath:"C:\Test_IIS_Sites\Sigmax.PT.PaxSigningServer\STS"
appcmd add site /name:Sigmax.PT.PaxSigningServer.API /bindings:http://*:80 /physicalpath:"C:\Test_IIS_Sites\Sigmax.PT.PaxSigningServer\API"
appcmd add site /name:Sigmax.PT.PaxSigningServer.Frontend /bindings:http://*:80 /physicalpath:"C:\Test_IIS_Sites\Sigmax.PT.PaxSigningServer\Frontend"

rem create AppPools
appcmd add apppool /name:Sigmax.PT.PaxSigningServer.API /managedRuntimeVersion:v4.0
appcmd add apppool /name:Sigmax.PT.PaxSigningServer.Frontend /managedRuntimeVersion:v4.0
appcmd add apppool /name:Sigmax.PT.PaxSigningServer.STS /managedRuntimeVersion:v4.0


rem assign AppPools to sites
appcmd set site /site.name:Sigmax.PT.PaxSigningServer.STS /[path='/'].applicationPool:Sigmax.PT.PaxSigningServer.STS
appcmd set site /site.name:Sigmax.PT.PaxSigningServer.API /[path='/'].applicationPool:Sigmax.PT.PaxSigningServer.API
appcmd set site /site.name:Sigmax.PT.PaxSigningServer.Frontend /[path='/'].applicationPool:Sigmax.PT.PaxSigningServer.Frontend
