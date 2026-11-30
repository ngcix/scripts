# DNS
/etc/resolv.conf
nameserver 107.10.86.176
nameserver 107.10.86.177


# SSL
1. Get cert file from computer
```shell
Get-ChildItem Cert:\LocalMachine\Root | Where-Object {$_.Subject -like "*Company_name*"}
```

2. Export cert pick all file
- E=**@Company_name.com, CN=Company_name SINGAPORE, OU=Regional GA & Security G, O=SAPL, L=Mapletree Business City, S=Singapore, C=SG

```shell
Export-Certificate -Cert (Get-Item Cert:\LocalMachine\Root\9DAA8E431D2A067125D5BABAB81F2BF6FA2A16CF) -FilePath C:\temp\Company_name-sg-1.cer

Export-Certificate -Cert (Get-Item Cert:\LocalMachine\Root\5B5CCD19823E306BAE977586DF2A8FC6734BC717) -FilePath C:\temp\Company_name-sg-2.cer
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
