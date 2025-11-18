:Drive-mapping
net use k: /delete /yes
net use k: \\sigmax2000.local\dfs\Applicaties /yes
net use l: /delete /yes
net use l: \\sigmax2000.local\dfs\ImagesMobile /yes
net use m: /delete /yes
net use m: \\sigmax2000.local\dfs\Users\albert-jan /yes
net use n: /delete /yes
net use n: \\sigmax2000.local\dfs\TempMobile /yes
net use o: /delete /yes
rem net use o: \\sigmax2000.local\dfs\pda /yes
net use q: /delete /yes
net use q: \\sigmax2000.local\dfs\sigmax /yes
net use r: /delete /yes
rem net use r: \\sigmax2000.local\dfs\mobileproducts /yes
net use s: /delete /yes
net use s: \\sigmax2000.local\dfs\LawEnforcement /yes
net use t: /delete /yes
rem net use t: \\sigmax2000.local\dfs\MobileInspection /yes
net use u: /delete /yes
rem net use u: \\sigmax2000.local\dfs\GovernmentProducts /yes
net use g: /delete /yes
rem net use g: \\sigmax2000.local\dfs\SSS /yes

rem wscript.exe \\sigmax2000.local\NETLOGON\Sigmax.vbs

rem \\tm01w2k3\ofcscan\autopcc
rem \\sigmax2000.local\dfs\Exclaimer$\ExSync.exe

:Exit