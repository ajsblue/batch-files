openssl genrsa -des3 -out c:\certs\RootCA.key 4096
openssl req -x509 -new -nodes -sha256 -days 730 -key c:\certs\RootCA.key -out c:\certs\RootCA.crt -config rootca.csr
openssl pkcs12 -export -out #/RootCA.p12 -inkey c:\certs\RootCA.key -in c:\certs\RootCA.crt
openssl pkcs12 -export -out #/RootCA.pem -inkey c:\certs\RootCA.key -in c:\certs\RootCA.crt
openssl pkcs12 -export -out #/RootCA.pfx -inkey c:\certs\RootCA.key -in c:\certs\RootCA.crt