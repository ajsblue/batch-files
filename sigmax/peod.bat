if exist VAL.cnf copy VAL.cnf VCF.cnf
if exist VAL.cnf copy VAL.cnf PVU.cnf
if exist \\beheerserver.sigmax.internal\DISKC\FTP\_eod rmdir /S /Q \\beheerserver.sigmax.internal\DISKC\FTP\_eod
if exist \\beheerserver.sigmax.internal\DISKC\FTP\eod ren \\beheerserver.sigmax.internal\DISKC\FTP\eod _eod
mkdir \\beheerserver.sigmax.internal\DISKC\FTP\eod
xcopy /S/E *.* \\beheerserver.sigmax.internal\DISKC\FTP\eod\
