# Digivice window flow on Faction Free

The addon parsed both window commands as `OPEN` because its Lua pattern excluded underscores. The item handler also toggled the pet when a partner was already chosen.

The addon now reads `OPEN_PARTNER` and `OPEN_EVOLUTION` in full. The plugin sends current state before opening the appropriate window. Color choice closes gossip and opens the existing grid for an unpaired character. Item use keeps the original color picker until color selection. Call and Dismiss stay on their spells.

The installed addon is outside Git. For a fresh copy of DigiviceUI 0.9.0, apply `module/DigiviceUI-flow.patch` from the addon directory with `git apply --no-index <path-to-patch>`. Reload the client UI after changing the addon.

## Trey’s in-game checks

1. Choose a color on a fresh character. The partner grid should open automatically.
2. Close the grid without choosing. Right-click the colored Digivice to reopen it.
3. Choose a partner. Right-click the Digivice to open the Digivolution window without summoning or dismissing the partner.
4. `/digivice partner` should still open the same grid.
