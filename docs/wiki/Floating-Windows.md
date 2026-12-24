### Overview

Floating windows are windows that are not part of the tiled columns.
Each workspace has its own floating layout, just like each workspace has its own tiled layout.

By default, floating windows open in workspace 1 and tiled windows open in workspace 2.
See [Workspaces](./Workspaces.md) for the fixed two-workspace model.
Dialogs with a parent window open in their parent's workspace, even when they float.

### Floating column

Floating windows live in an invisible fullscreen-width column at the right end of the scrolling strip, after all tiled columns.
The floating column exists only while the workspace has at least one floating window.
Floating windows are only visible while the floating column is in view.

The view scrolls horizontally to and from the floating column just like it scrolls between tiled columns.
When the floating column is in view, it covers the full width of the view, so horizontal scrolling snaps to it like to any other column.

- Use `focus-column-right` from the last tiled column to reach the floating column.
- Use `focus-column-left` from the floating column to go back to the last focused tiled column.
- `focus-column-last` also goes to the floating column.
- `switch-focus-between-floating-and-tiling` switches focus between the tiled layout and the floating layout.
- When you focus a tiled window, the view scrolls back to the tiled column you were on before.
- When you focus a floating window, the view scrolls to the floating column.
- When the last floating window closes, the floating column disappears and the view returns to the last focused tiled column.

If a workspace has only floating windows, the floating column is the only column in its strip.
Use workspace switching to move between workspace 1 and workspace 2.

### Cascading new windows

New floating windows open in a cascade.
The first window opens at the top-right corner of the working area, with 15 logical pixels of padding from the struts.
Each next window opens 30 logical pixels down and left from the previous one.
When a window would pass the bottom or left edge, the next window restarts from the top-left corner, also with 15 logical pixels of padding.
From there, windows cascade down and right in 30 logical pixel steps.
When the cascade reaches the bottom-right edge, it restarts from the top-left corner again.

You can change where a window opens with the `default-floating-position` window rule, or move it by dragging it.
A floating window remembers its position when it is moved or toggled.

### Automatic floating

New windows automatically float if they have a parent (for example dialogs) or if they have a fixed size (for example splash screens).

To change a window between floating and tiling:

- Use the `toggle-window-floating` bind (bound to <kbd>Mod</kbd><kbd>V</kbd> by default).
- Use `move-window-to-floating` or `move-window-to-tiling`.
- Right click while dragging or moving the window.
- Tap with a second finger while moving a window on a touchscreen.

You can force a window to open as floating, or disable automatic floating, with the `open-floating true/false` window rule.

### Focus and movement

`switch-focus-between-floating-and-tiling` switches focus between the tiled layout and the floating layout in the current workspace.
When focused on the floating layout, binds like `focus-column-right` operate on the focused floating window.

`focus-floating` focuses the floating layout directly, and `focus-tiling` focuses the tiling layout directly.

You can precisely position a floating window with a command like:

```sh
cyri msg action move-floating-window -x 100 -y 200
```

The `default-floating-position` window rule can set a default position relative to the working area corners, for example `x=10 y=10 relative-to="bottom-right"`.
