![Payday showing 5 days to go](screenshot.png)

# Payday

A small Omarchy app that counts down the days until your next payday. Pick the day of the month you get paid, once, and the window shows the days left and the date of your next payday. On payday it says so, and points at next month.

The payday day can be any day from 1 to 31. In a month that doesn't have that day, payday falls on the month's last day (31 becomes 28 or 29 in February, 30 in April, and so on). The countdown rolls over at midnight by itself, follows Omarchy's theme and language live, and keeps the whole palette light or dark.

The setting is saved atomically in `~/.config/payday/config.json`.

## Shortcuts

| Key | Action |
| --- | --- |
| `Space` or `P` | Set the payday day |
| `?` | Show or hide the shortcuts |
| `Q` | Quit |
| `Enter` | Save the day in the dialog |
| `Esc` | Close the dialog |
| `−` / `+` | Step the day down or up in the dialog |

## Build and test

```sh
bin/build
bin/test
cmake --install build --prefix ~/.local
```

Installing makes the app appear in the Omarchy app launcher (Super + Space) as **Payday** / **出糧倒數**.

## Languages

English, Traditional Chinese (`zh-TW`), Danish (`da`), and Arabic (`ar`) ship in `src/i18n/`. A missing string falls back to English.
