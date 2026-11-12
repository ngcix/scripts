# Share the internet from a phone to all wlan devices

**AP (OpenWRT):**
Edit LAN interface: DHCP Server -> Advanced ->DHCP-Options
- Set default gateway IP to phone's IP: `3,<PHONE_IP>`
- Need det dns to `<DNS2>` & `<DNS1>`: `6,<DNS1>,<DNS2>`

**Phone:**
- Turn on both wlan and mobile data
- Run this script (root)

```sh
#!/system/bin/sh

exec > /data/local/tmp/log 2>&1
set -x

sleep 5

ip rule add from "$LAN_NETWORK"/24 lookup rmnet_data0 pref 9000

ip rule add to "$LAN_NETWORK"/24 lookup local_network pref 8900
ip rule add to "$LAN_NETWORK"/24 lookup wlan0 pref 8901

sysctl -w net.ipv4.ip_forward=1
iptables -F FORWARD
iptables -t nat -F POSTROUTING
iptables -t nat -A POSTROUTING -o rmnet_data0 -j MASQUERADE
iptables -A FORWARD -i wlan0 -o rmnet_data0 -j ACCEPT
iptables -A FORWARD -i rmnet_data0 -o wlan0 -m state --state RELATED,ESTABLISHED -j ACCEPT
iptables -A FORWARD -p tcp --tcp-flags SYN,RST SYN -j TCPMSS --clamp-mss-to-pmtu
```

- Debug: give this output to AI
```sh
ip link
ip route
iptables-save
ip rule show
```

# Auto run

### Userdebug/ remounted

1. Add permission and SELinux label
```sh
chown root:shell /system/bin/ips
chmod 755 /system/bin/ips
chcon u:object_r:system_file:s0 /system/bin/ips
```
2. Edit /system/etc/init/init.network.rc

```sh
service ips_setup /system/bin/sh /system/bin/ips
    class main
    user root
    group root system inet net_admin net_raw
    disabled
    oneshot
    seclabel u:r:su:s0

on property:sys.boot_completed=1
    start ips_setup
```

OR

```sh
on property:sys.boot_completed=1
    exec u:r:su:s0 root root -- /system/bin/sh /system/bin/ips
```

### Magisk
Put script to /data/adb/service.d/__scritp.sh
