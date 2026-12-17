UNIVERSAL OBS COUNTER — v0.1
Requires AutoHotkey v2 on Windows and OBS Studio.

1. Extract the entire folder somewhere writable, e.g. Documents\OBS Counter.
2. Optional: copy poorbeli.png into that folder (or change icon in config.json).
   The icon is hidden if the file is absent. No image is included.
3. Run Counter.ahk. It starts in the notification area (system tray).
4. In OBS add a Browser source, check Local file, choose overlay.html.
   Suggested source dimensions: 600 x 240. Resize/crop in OBS as desired.
   Keep the background transparent. No web server required.
5. Configure the VSD to send Ctrl+Alt+F9 (increment) and Ctrl+Alt+F10
   (decrement). You can change these in config.json. Use a single keypress,
   not a repeating macro. The tray also has increment/decrement/set/reset.
6. Edit config.json (valid JSON) to customize title, minimum digit count,
   horizontal/stacked layout, icon, fonts, sizes, colors and hotkeys.
   Right-click the tray icon and select Reload configuration after editing.
   Refresh the OBS browser source if you replace an icon with the same name.
   Set "iconCircular" to true to clip the icon to a circle, or false for the
   normal rectangular icon frame.

The current number is saved in count.txt. state.js is automatically generated
by the script; do not edit it. Reset is disabled as a hotkey by default to avoid
accidental resets, but is available in the tray with confirmation. Counter
length is minimum padding, not a maximum (999 becomes 1000).

AHK hotkey notation: ^ Ctrl, ! Alt, + Shift, # Win. Example: ^!F9.
Fonts must be installed on Windows. Icon paths should be relative to this folder.
This version uses local JavaScript file polling (4 updates/second) in the OBS
browser source. If the counter changes in count.txt but the overlay does not,
refresh the browser source; if it still fails, the local-file policy of your
OBS/CEF build may require an alternative integration.

This prototype has not been run in Windows/OBS in the development environment.
