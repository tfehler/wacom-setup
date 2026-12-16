# Wacom setup

Tiny script to map a Wacom tablet to a single monitor and set its rotation, using two simple menus.

Requires an X11 session.

## Install

```bash
sudo apt update
sudo apt install git dialog xinput x11-xserver-utils xserver-xorg-input-wacom

git clone ssh://git@github.com/tfehler/wacom-setup.git ~/.local/share/wacom-setup
mkdir -p ~/.local/bin
ln -sf ~/.local/share/wacom-setup/wacom-setup.sh ~/.local/bin/wacom-setup
```

If `~/.local/bin` did not exist before, log out and back in so it is added to your `PATH`.

## Use

Plug in the tablet and run:

```bash
wacom-setup
```

The settings are lost when you unplug the tablet or log out. Your last choice is saved, so you can reapply it without the menus:

```bash
wacom-setup --restore
```

## Update

```bash
git -C ~/.local/share/wacom-setup pull
```

## Uninstall

```bash
rm -rf ~/.local/share/wacom-setup ~/.config/wacom-setup
rm -f ~/.local/bin/wacom-setup
```
