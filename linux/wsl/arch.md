# WSL

## temp set proxy
tee /etc/environment << 'EOF'
http_proxy=socks5h://localhost:9999
https_proxy=socks5h://localhost:9999
all_proxy=socks5h://localhost:9999

HTTP_PROXY=socks5h://localhost:9999
HTTPS_PROXY=socks5h://localhost:9999
ALL_PROXY=socks5h://localhost:9999

no_proxy="localhost,127.0.0.1,.anthropic.com,anthropic.com,claude.ai,.claude.ai,claude.com,.claude.com,sentry.io,.sentry.io,chatgpt.com,.chatgpt.com,openai.com,.openai.com,.samsung.net,.secsso.net,.samsung.com,.samsungif.com"
NO_PROXY="localhost,127.0.0.1,.anthropic.com,anthropic.com,claude.ai,.claude.ai,claude.com,.claude.com,sentry.io,.sentry.io,chatgpt.com,.chatgpt.com,openai.com,.openai.com,.samsung.net,.secsso.net,.samsung.com,.samsungif.com"
EOF

source /etc/environment

## Ignore ssl with http proxy
sed -i 's|#XferCommand = /usr/bin/curl|XferCommand = /usr/bin/curl -k|' /etc/pacman.conf

pacman-key --init
pacman-key --populate archlinux

<!-- ## GPG proxy for root and all users
mkdir -p ~/.gnupg
echo "http-proxy http://107.98.150.183:10033" > ~/.gnupg/dirmngr.conf
gpgconf --kill dirmngr -->

## run pacman
pacman -Syu --noconfirm

## Neccessary packages
pacman -S fish micro sudo 

## Locale
locale-gen en_US.UTF-8
sed -i '/^#en_US.UTF-8 UTF-8/s/^#//' /etc/locale.gen
locale-gen

echo "LANG=en_US.UTF-8" > /etc/locale.conf
echo "LC_ALL=en_US.UTF-8" >> /etc/locale.conf

<!---------------------------------USER SPACE--------------------------------->

## add user
useradd -m -G wheel nc
passwd nc
micro /etc/sudoers

```diff
--# %wheel ALL=(ALL:ALL) ALL
++%wheel ALL=(ALL:ALL) ALL
```
su nc

## set fish as default shell
chsh -s /usr/bin/fish # for root
chsh -s /usr/bin/fish nc

## GPG proxy for user
mkdir -p ~/.gnupg
echo "socks5h://localhost:9999" >> ~/.gnupg/dirmngr.conf
gpgconf --kill dirmngr

## Custom pacman downloader
micro /etc/pacman.conf

```diff
--XferCommand = /usr/bin/curl -k -L -C - -f -o %o %u
++#XferCommand = /usr/bin/curl -k -L -C - -f -o %o %u

--#Color
--NoProgressBar
++Color
++#NoProgressBar
++ILoveCandy
```

## update
sudo pacman -Syu
