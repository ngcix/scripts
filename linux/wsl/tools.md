```sh
starship
fastfetch
yazi        # file browser
nwg-look    # theme
```

## proxy for fish in config file
set -gx http_proxy socks5h://localhost:9999
set -gx https_proxy socks5h://localhost:9999
set -gx all_proxy socks5h://localhost:9999

## AUR yay
<!-- sudo pacman -Syu ca-certificates ca-certificates-utils -->
sudo pacman -S base-devel
git clone https://aur.archlinux.org/yay.git
cd yay
makepkg -si

## Fix file manager network
sudo pacman -S gvfs


## P4
yay -S p4
yay -S p4v

sudo pacman -S --needed nss libxi libxrender libxrandr libxcursor libxkbfile
<!-- sudo pacman -S --needed mesa lib32-mesa vulkan-swrast -->