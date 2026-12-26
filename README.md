# 🎉 Caelestia Seasonal Bar

Animations for the [Caelestia shell](https://github.com/caelestia-dots/shell) bar on Hyprland that change with the calendar. ❄️🌸🏮

## 📸 Screenshots
<!-- gallery:start -->

<p align="center">
  <img src="screenshots/birthday2.png" alt="birthday2" title="birthday2" height="600">
  <img src="screenshots/birthday.png" alt="birthday" title="birthday" height="600">
  <img src="screenshots/christmas.png" alt="christmas" title="christmas" height="600">
  <img src="screenshots/snowfall.png" alt="snowfall" title="snowfall" height="600">
  <img src="screenshots/water.png" alt="water" title="water" height="600">
  <img src="screenshots/flower.gif" alt="flower" title="flower" height="600">
  <img src="screenshots/newyear.gif" alt="newyear" title="newyear" height="600">
  <img src="screenshots/santa.gif" alt="santa" title="santa" height="600">
</p>

<!-- gallery:end -->

## ✨ What you get

| Event | Animation |
|---|---|
| 🎄 Christmas | Snow piles up, gifts drop, Santas visit |
| 🎆 New Year / Nepali New Year | Rockets, sky lanterns, cursive greeting |
| 🌹 Valentine's | Slow flowers and hearts |
| 🎂 Birthday | Cake, candles, balloons, confetti |
| 🔱 Shivaratri | Shiva and Nandi |
| 🎃 Halloween | Bats, ghost, pumpkins |
| 🪔 Tihar, 🪁 Dashain, 🎨 Holi | Festival drawings |
| 🥧 Pi Day, 💧 Water Day, 🏹 Ram Navami, 🪷 Buddha Jayanti, 🧵 Janai Purnima | Small quiet scenes |

## 📋 Requirements
- Arch Linux (or similar) with Hyprland
- Caelestia shell
- `git`, `qt6-svg` and, for some symbols, `noto-fonts`

## 🚀 Installation

1. Install the tools:
   ```bash
   sudo pacman -S --needed git qt6-svg noto-fonts
   ```
2. Download this project (replace `YOUR-USERNAME`):
   ```bash
   git clone https://github.com/YOUR-USERNAME/caelestia-seasonal.git
   cd caelestia-seasonal
   ```
3. Run the installer:
   ```bash
   ./install.sh
   ```
4. Restart the shell:
   ```bash
   caelestia shell -k
   caelestia shell -d
   ```

The installer copies the shell to `~/.config/quickshell/caelestia` if needed, adds the files and backs up `BarWrapper.qml` before editing it.

> ⚠️ A copy of the shell in your home folder does not receive package updates. After a big Caelestia update, copy the shell again and rerun the installer.

## ▶️ How to run and test
It runs by itself on event days. To preview any scene now:

```bash
./scripts/season.sh christmas
```

Names: `christmas` `newyear` `nepalinewyear` `valentine` `birthday` `shivaratri` `halloween` `tihar` `dashain` `holi` `piday` `water` `ramnavami` `buddha` `janai`

Go back to the calendar:

```bash
./scripts/season.sh
```

## ⚙️ Customise
All in `~/.config/quickshell/caelestia/modules/bar/`:

- 📅 **Dates:** the `events` list in `SeasonalEffect.qml`.
- 🎂 **Your birthday:** change the `birthday` line (the default is only an example).
- ⏱️ **Breaks:** the `breaks` list, as `[seconds playing, seconds resting]`.
- ↕️ **Position:** `lift` or `menLift` inside a scene file.
- 🎄 **Christmas speed:** `buildMinutes` and `slow` in `ChristmasScene.qml`.

> 🗓️ Dates written with a year follow 2027 calendars. Update them each year.

## 📊 Performance
On one machine, Christmas used about 10% of one CPU core, and the shell was close to idle with no animation running. Your results may differ.

## 🛠️ Troubleshooting
- **Nothing shows:** run `caelestia shell -k; caelestia shell` and read the errors.
- **Missing characters or gifts:** install `qt6-svg`.
- **Hidden behind icons:** this is intentional; raise `lift` to move a scene.

## 🗑️ Uninstall
```bash
./uninstall.sh
```

## 📜 Licence
Code: [GPL-3.0](LICENSE). Font: Great Vibes, [SIL Open Font License](licenses/GreatVibes-OFL.txt).
