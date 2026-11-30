# DNS
/etc/resolv.conf
nameserver 127.0.0.1
nameserver 127.0.0.1


# SSL
1. Get cert file from computer
```shell
Get-ChildItem Cert:\LocalMachine\Root | Where-Object {$_.Subject -like "*Company_name*"}
```

2. Export cert pick all file

```shell
Export-Certificate -Cert (Get-Item Cert:\LocalMachine\Root\*****) -FilePath C:\temp\Company_name-sg-1.cer

Export-Certificate -Cert (Get-Item Cert:\LocalMachine\Root\*****) -FilePath C:\temp\Company_name-sg-2.cer
```
3. Import on ssh

```sh
openssl x509 -inform DER -in /mnt/c/temp/Company_name-sg-1.cer -out /tmp/Company_name-sg-1.pem
openssl x509 -inform DER -in /mnt/c/temp/Company_name-sg-2.cer -out /tmp/Company_name-sg-2.pem

sudo cp /tmp/Company_name-sg-1.pem /etc/ca-certificates/trust-source/anchors/Company_name-sg-1.crt
sudo cp /tmp/Company_name-sg-2.pem /etc/ca-certificates/trust-source/anchors/Company_name-sg-2.crt
sudo trust extract-compat
```

4. Restart IDE
