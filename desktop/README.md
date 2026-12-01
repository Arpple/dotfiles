varios desktop setting and installation

# Rofi
application launcher

install
```sh
yay -S rofi
```

create keyboard shortcut and make it run this command
```sh
rofi -show drun -theme Monokai -icon-theme "Tela-circle" -show-icons
```


# KWallet
store secrets (google token, chrome, discord). don't disable it, apps silently fail to save secrets.

```sh
yay -S kwalletmanager
kwriteconfig6 --file kwalletrc --group Wallet --key Enabled true
```

no password prompt with autologin: KWalletManager > `kdewallet` > `Change Password...` > leave empty (stored unencrypted). forgot password: delete it, create new `kdewallet` (Blowfish) with empty password.

# Calendar
google calendar in panel clock, add events with merkuro (widget is view only)

```sh
yay -S kdepim-runtime kdepim-addons merkuro
systemctl --user restart plasma-plasmashell
```

- Merkuro: `Settings > Calendar Sources > Add > Google Groupware`, sign in (needs KWallet). if Add event does nothing, account isn't configured
- each clock: `Configure Digital Clock > Calendar`, tick `Calendar Events`, then tick google calendar in `Calendar Events` page

# Sound 

## Easy Effect
sound and volume effect use to apply noise canceling program

```
yay -S easyeffects libdeep_filter_ladspa-bin
```

add `Echo Canceller` and `Deep Noise Remover`. always use `Easy Effect Source` as input insted of mic directly

## Bluetooth Headphone Mode
force bluetooth headphones to always use A2DP (high quality headphone mode) and never switch to HSP/HFP headset mode. this disables bluetooth microphones (remove the `bluez5.roles` line to bring them back). see `wireplumber/wireplumber.conf.d/51-bluez-no-headset.conf`

link config and restart wireplumber
```sh
ln -s "$PWD/wireplumber" ~/.config/wireplumber
systemctl --user restart wireplumber
```

restart disconnects bluetooth devices, reconnect them after
```sh
bluetoothctl connect <MAC>
```

check active profile is `a2dp-sink`
```sh
pactl list cards | grep -A30 bluez_card | grep 'Active Profile'
```


# Mount Share HDD
to auto mount HDD shared with Windows

## Windows Fast Startup
disable Fast Startup in Windows Power Options before accessing the partition from Linux to avoid "unclean" filesystem errors.

## Mount
identify disk and note the UUID
```sh
lsblk -f
sudo blkid
```

create mount point
```sh
sudo mkdir -p /mnt/data
```

config auto mount in `/etc/fstab` add
```sh
# Shared Windows NTFS HDD
UUID=XXXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXXX  /mnt/data  ntfs-3g  defaults,uid=1000,gid=1000,umask=0022,windows_names  0  0
```

# Video
## mpv
install and link config (auto-selects subtitle by track title, see `mpv/script-opts/sub_title.conf`)
```sh
yay -S mpv
ln -s "$PWD/mpv" ~/.config/mpv
```

single instance: opening a new video plays it in the running mpv instead of a new window (needs `socat`)
```sh
ln -s "$PWD/mpv/mpv-single" ~/.local/bin/mpv-single
sed 's|^Exec=mpv |Exec=mpv-single |' /usr/share/applications/mpv.desktop > ~/.local/share/applications/mpv.desktop
```
