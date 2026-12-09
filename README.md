# Ciao Bella

A playful Garmin watch face for the Forerunner 165 / 165 Music and 255 Music. The time is drawn as wobbly, hand-drawn pastel digits that are redrawn every minute and on each wrist raise. Four configurable corners can show the date, battery, steps, heart rate or calories. There's also an analog style with crayon hands on a hand-drawn dial.

| Classic | Each field its own colour | Analog | Always-on (wrist down) | Forerunner 255 Music |
|:-:|:-:|:-:|:-:|:-:|
| ![Classic](screenshots/fr165m-classic.png) | ![Per-field colours](screenshots/fr165m-per-field.png) | ![Analog](screenshots/fr165m-analog.png) | ![Always-on](screenshots/fr165m-always-on.png) | ![Forerunner 255 Music](screenshots/fr255m-classic.png) |

## Setup (once)

Requires the Connect IQ SDK, installed with [`connect-iq-sdk-manager-cli`](https://github.com/lindell/connect-iq-sdk-manager-cli), and a developer key at `~/.connectiq/developer_key.der`.

No developer key yet? Create one (any key works for building your own copy):

```bash
mkdir -p ~/.connectiq
openssl genrsa -out ~/.connectiq/developer_key.pem 4096
openssl pkcs8 -topk8 -inform PEM -outform DER -nocrypt \
  -in ~/.connectiq/developer_key.pem -out ~/.connectiq/developer_key.der
```

Download your watch's device profile with `connect-iq-sdk-manager-cli device download -d <device> --include-fonts` (`fr165m`, `fr165` or `fr255m`) and build with `make build DEVICE=<device>`.

On macOS the SDK looks for devices in `~/Library/Application Support/Garmin/ConnectIQ`, but the CLI downloads them to `~/.Garmin/ConnectIQ`. Link them:

```bash
D=~/Library/Application\ Support/Garmin/ConnectIQ
mkdir -p "$D"
ln -s ~/.Garmin/ConnectIQ/Devices "$D/Devices"
ln -s ~/.Garmin/ConnectIQ/Fonts "$D/Fonts"
```

## Commands

| Command        | What it does                                                                |
|----------------|-----------------------------------------------------------------------------|
| `make build`   | Build `bin/ciaobella.prg` for `DEVICE` (default `fr165m`)                    |
| `make test`    | Run the unit tests in the simulator                                         |
| `make run`     | Build and load the face into the simulator                                  |
| `make live`    | Load a build that redraws every second (to watch the variation) |
| `make gallery` | Load a sheet of every digit, symbol and icon (both colour modes), redrawn every second |
| `make shot`    | Build, load and screenshot to `bin/shot.png` |
| `make package` | Build the release `bin/ciaobella.iq` for upload                             |

`make shot` needs Screen Recording permission for your terminal (System Settings → Privacy & Security).

## Settings

In Garmin Connect (phone), under the face's settings:

- **Clock style**: Digital (default) or Analog.
- **Top left / Top right / Bottom left / Bottom right**: Date, Battery, Steps, Heart rate, Calories or Empty. Default is date, battery, steps, heart rate.
- **Field colours**: Classic (red icons, white numbers) or Each field its own colour.

Settings only appear for store or beta installs, not sideloaded builds.

## Installing on the watch

**Private beta (recommended):** run `make package`, upload `bin/ciaobella.iq` as a beta app at <https://apps-developer.garmin.com/>, then install it from the Connect IQ app on your phone.

**Sideload (quick checks, default settings only):** copy `bin/ciaobella.prg` into `GARMIN/Apps` on the watch with an MTP app such as OpenMTP. Remove it before installing the beta, because both use the same app id.
