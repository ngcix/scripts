## Fix bug
dbus[10973]: Unable to set up transient service directory: XDG_RUNTIME_DIR "/mnt/wslg/runtime-dir" can be written by others (mode 040777)


```sh
# Sửa lỗi XDG_RUNTIME_DIR cho D-Bus và ứng dụng GUI
export USER_RUNTIME_DIR="/tmp/runtime-$USER"

if [ ! -d "$USER_RUNTIME_DIR" ]; then
    mkdir -p "$USER_RUNTIME_DIR"
    chmod 700 "$USER_RUNTIME_DIR"
fi

export XDG_RUNTIME_DIR="$USER_RUNTIME_DIR"
```

```sh
# Link Wayland socket từ WSLg vào thư mục runtime mới
if [ -S "/mnt/wslg/runtime-dir/wayland-0" ] && [ ! -S "$XDG_RUNTIME_DIR/wayland-0" ]; then
    ln -sf /mnt/wslg/runtime-dir/wayland-0 $XDG_RUNTIME_DIR/wayland-0
    ln -sf /mnt/wslg/runtime-dir/wayland-0.lock $XDG_RUNTIME_DIR/wayland-0.lock
fi
```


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
