![Payday showing 5 days to go](screenshot.png)

# Payday

A small Omarchy app that counts down the days until your next payday. Pick the day of the month you get paid, once, and the window shows the days left and the date of your next payday. On payday it says so, and points at next month. Under the date, a randomly picked encouraging line gives the countdown a little boost; click the line or press `R` for another one.

The payday day can be any day from 1 to 31. In a month that doesn't have that day, payday falls on the month's last day (31 becomes 28 or 29 in February, 30 in April, and so on). The countdown rolls over at midnight by itself, follows Omarchy's theme and language live, and keeps the whole palette light or dark.

The setting is saved atomically in `~/.config/payday/config.json`.

## Shortcuts

| Key | Action |
| --- | --- |
| `Space` or `P` | Set the payday day |
| `R` | Draw another encouraging line (or click the line) |
| `?` | Show or hide the shortcuts |
| `Q` | Quit |
| `Enter` | Save the day in the dialog |
| `Esc` | Close the dialog |
| `−` / `+` | Step the day down or up in the dialog |

## Top bar countdown

![Payday bar widget](bar-widget.png)

The bar widget in `plugin/` shows the same countdown in the Omarchy top bar: a calendar-clock icon with the days left, turning to the payday label in the urgent color on payday itself. Hovering shows the next payday date, and clicking opens or focuses Payday.

It reads the same `~/.config/payday/config.json`, so changing the day in the app updates the bar immediately, and it follows the Omarchy language just like the window.

To install it and put it beside the clock:

```sh
mkdir -p ~/.config/omarchy/plugins/eric.payday
cp -R plugin/. ~/.config/omarchy/plugins/eric.payday/
omarchy plugin validate ~/.config/omarchy/plugins/eric.payday
omarchy-shell shell rescanPlugins
omarchy bar put eric.payday --section centerEnd --index 0
```

To take it off the bar again: `omarchy plugin disable eric.payday`.

## Build and test

```sh
bin/build
bin/test
cmake --install build --prefix ~/.local
```

Installing makes the app appear in the Omarchy app launcher (Super + Space) as **Payday** / **出糧倒數**.

## License

Payday is released under the [Apache License 2.0](LICENSE). Starter files from the Omarchy app templates remain under the MIT License, as recorded in [NOTICE](NOTICE).

## Languages

English, Traditional Chinese (`zh-TW`), Danish (`da`), and Arabic (`ar`) ship in `src/i18n/` for the window and `plugin/i18n/` for the bar widget. A missing string falls back to English.
