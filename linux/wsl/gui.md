## Config fish
```
if status is-interactive
    set -U fish_greeting ""
    set -gx http_proxy socks5h://localhost:9999
    set -gx https_proxy socks5h://localhost:9999
    set -gx all_proxy socks5h://localhost:9999

    set -gx HTTP_PROXY $http_proxy
    set -gx HTTPS_PROXY $https_proxy
    set -gx ALL_PROXY $all_proxy
    set -gx NO_PROXY $no_proxy

    set -gx DONT_PROMPT_WSL_INSTALL 1
```


# Fix GUI WSLG

1. must have prefix
dbus-run-session nautilus

2. config fish:
```sh
if status is-interactive
    set -U fish_greeting ""
    set -gx http_proxy socks5h://localhost:9999
    set -gx https_proxy socks5h://localhost:9999
    set -gx all_proxy socks5h://localhost:9999

    set -gx HTTP_PROXY $http_proxy
    set -gx HTTPS_PROXY $https_proxy
    set -gx ALL_PROXY $all_proxy
    set -gx NO_PROXY $no_proxy

    set -gx DONT_PROMPT_WSL_INSTALL 1

    # GUI
    set -gx GALLIUM_DRIVER zink
    set -gx MESA_LOADER_DRIVER_OVERRIDE d3d12
    
    set -gx GDK_SCALE 1
    set -gx GDK_DPI_SCALE 1
    set -gx XDG_CURRENT_DESKTOP GNOME
    set -gx XDG_RUNTIME_DIR /run/user/(id -u)
        
    set -gx GDK_BACKEND x11
    set -gx XDG_SESSION_TYPE x11

    set -gx MESA_LOADER_DRIVER_OVERRIDE swrast
    set -gx GALLIUM_DRIVER llvmpipe
    set -gx GVFS_DISABLE_FUSE 1
    set -gx GIO_USE_VFS local

    # alias nautilus="dbus-run-session nautilus"
    # alias gnome-control-center="dbus-run-session gnome-control-center"
    # alias gnome-tweaks="dbus-run-session gnome-tweaks"
end

alias codium='/mnt/d/HQ_APKFiles/Programs/VSCodium/bin/codium'

```
