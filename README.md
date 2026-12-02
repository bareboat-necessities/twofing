# twofing

twofing is a daemon which runs in the background and recognizes two-finger gestures performed on a touchscreen and converts them into mouse and keyboard events. This way, such gestures can be used in almost all existing applications (even ones where you wouldn’t expect it, like Wine applications) without having to modify them.

# Installation

## Install a Debian release package

Current releases provide Debian packages for Bookworm and Trixie on `amd64`,
`arm64`, and `armhf`. Run `dpkg --print-architecture` to check your target and
use `debian-packages.json` to select the asset for your suite and architecture.
The release includes `SHA256SUMS` to verify downloads. [GitHub Releases](https://github.com/bareboat-necessities/twofing/releases)

Download the selected `twofing_*.deb` into an empty directory, then install it
with the official Debian sources enabled for dependencies.

```sh
sudo apt install ./twofing_*.deb
```

Start `twofing` from your X11 session after connecting the touchscreen. For
optional display manager integration, see the configuration and session hook
examples under `/usr/share/doc/twofing/examples/`. Install
`xserver-xorg-input-evdev` before enabling the `70-twofing.conf` example.

The optional `twofing-src` package installs the Debian source description and
archive under `/usr/src/twofing/`. Extract the `.dsc` from a writable directory
with `dpkg-source -x`, available in Debian's `dpkg-dev` package. The same source
files are available directly in the release.

The previous Trixie packages and flat APT indexes are available in the
[historical v0.7.3 release](https://github.com/bareboat-necessities/twofing/releases/tag/v0.7.3).

## Build from source

```
sudo apt-get install \
  build-essential \
  libx11-dev \
  libxtst-dev \
  libxi-dev \
  x11proto-randr-dev \
  libxrandr-dev \
  xserver-xorg-input-evdev \
  xserver-xorg-input-evdev-dev
make
sudo make install
```

For an evdev device that needs third-button emulation, create an X11
configuration file and add the following section to it.

```
Section "InputClass"
  Identifier "calibration"
  Driver "evdev"
  MatchProduct "{{ put your device name here, get it with xinput list }}"

  Option "EmulateThirdButton" "1"
  Option "EmulateThirdButtonTimeout" "750"
  Option "EmulateThirdButtonMoveThreshold" "30"
EndSection
```
## Special install script for Argonaut M7
An install script for the Argonaut M7 (courtesy of Mikhail Grushinskiy) can be found here: https://github.com/bareboat-necessities/my-bareboat/blob/master/twofing/rpi_twofing_install.sh
