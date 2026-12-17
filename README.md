# S.C.A.F. Rig Clock

A sci-fi "rig" clock widget for KDE Plasma 6, in rectangular and round styles.

| Rectangular | Round |
|---|---|
| ![Rectangular style](screenshots/rectangular.png) | ![Round style](screenshots/round.png) |

*Previews rendered with sample data.*

## Features
- Time (12 or 24 hour) and date
- Battery level, voltage and state, or RAM use on machines without a battery
- Pulse line driven by CPU load (animation can be turned off)
- Local temperature and conditions
- Editable heading and label

## Requirements
KDE Plasma 6. On Arch:

    sudo pacman -S --needed plasma5support ksystemstats libksysguard

## Install
    git clone https://github.com/cook-cxb/scaf-rig-clock.git
    cd scaf-rig-clock
    kpackagetool6 -t Plasma/Applet -i ./package

Use `-u` instead of `-i` to update. Then right-click the desktop, choose
**Add Widgets** and add **S.C.A.F. Rig Clock**.

To remove it:

    kpackagetool6 -t Plasma/Applet -r io.github.cook-cxb.scafrigclock

## Configure
Right-click the clock and open its settings to pick the style and enter your
latitude and longitude. See [LOCATIONS.md](LOCATIONS.md) for major cities.

Weather is off until you enter a location. Your coordinates are then sent to
Open-Meteo every 15 minutes.

## Build the store package
    cd package && zip -r ../scaf-rig-clock-0.1.0.plasmoid .

## Credits and licenses
- Code: GPL-2.0-or-later, see [LICENSE](LICENSE)
- Weather data by [Open-Meteo.com](https://open-meteo.com/), licensed under
  [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Values are rounded
  and weather codes are simplified. The free API is for non-commercial use.
- [DSEG font](https://github.com/keshikan/DSEG) by keshikan, SIL Open Font License 1.1
- Frame artwork and code were made with AI assistance (Gemini and Claude)

## Contact
cook-cxb, letmecookfornow@gmail.com
