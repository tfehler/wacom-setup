# Wacom setup

Tiny script to map a Wacom tablet to one monitor and set its rotation, using two simple menus.

Requires an X11 session.

## Install

```bash
sudo apt update
sudo apt install git dialog xinput x11-xserver-utils xserver-xorg-input-wacom

git clone <repository-url> ./wacom-setup
mkdir -p ~/.local/bin
ln -s ./wacom-setup/wacom-setup.sh ~/.local/bin/wacom-setup
```

If `~/.local/bin` did not exist before, log out and back in so it is added to your `PATH`.

## Use

Plug in the tablet and run:

```bash
wacom-setup
```

The settings are lost when you unplug the tablet or log out, so run it again afterwards.

## Update

```bash
git -C ./wacom-setup pull
```
