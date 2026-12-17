I stream sometimes and I am an admitted horrible souls-like player. I wanted to place a death counter on OBS so I wrote a small autohotkey script to do this.

OBS Universal Counter v0.2 installation instructions:

Required: AutoHotKey v2.0+ (I'm using 2.0.33 as of 2026/12/17)

1. In OBS:
  a. Add a BROWSER source.
  b. Click LOCAL FILE
  c. Click BROWSE next to local file.
  d. Select the COUNTER.HTML file.
  e. For defaults, set WIDTH to 400 and HEIGHT to 100.
  f. Click OK.
2. Run COUNTER.EXE (or COUNTER.AHK if you prefer not to use the compiled version)
3. It will ask for a counter file.
  a. If you do NOT have a file, click NEW COUNTER.
    i. Give it a name. It will create a <name>.count file in the program directory.
    ii. It will also create a COUNTER.ACTIVE file that lets the app know which file you selected.
  b. If you DO have a file, click the count file.
    i. It will update the COUNTER.ACTIVE file with the file you selected.
4. The counter will appear on the overlay.

To customize the layout, you can modify the COUNTER.JSON file to your liking.

It updates the page every 250ms. You can change this by editing the number on line 124 (as of v0.2) that says:
  setTimeout(poll, 250);

Change the 250 (in milliseconds) to the speed you wish it to update.

Enjoy!

-LordBelialz
