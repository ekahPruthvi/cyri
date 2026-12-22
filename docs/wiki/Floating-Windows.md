### Overview

<sup>Since: 25.01</sup>

Floating windows in cyri always show on top of the tiled windows in the same column.

> [!NOTE]
> Each monitor has two fixed workspaces. Workspace 1 holds floating windows and workspace 2 holds tiled windows.
> New floating windows open in workspace 1, and new tiled windows open in workspace 2.
> Switching a window between floating and tiled moves it to the matching workspace.
> Dialogs with a parent window open in the parent's workspace.
> Fullscreen works on windows in either workspace.

Each workspace/monitor has its own floating layout, just like each workspace/monitor has its own tiling layout.

New floating windows open in a cascade.
The first window opens at the top-right of the working area, with 5 logical pixels of padding from the struts.
Each next window opens diagonally down and left from the previous one.
When a window would pass the bottom or left edge, the next window restarts from the top-left corner, with 5 logical pixels of padding.
From there, windows cascade diagonally down and right.
When the cascade reaches the bottom-right edge, it restarts from the top-left corner again.

<sup>Since: next release</sup> Floating windows live in an invisible fullscreen-width column at the right end of the scrolling strip, after all tiled columns.
The view scrolls horizontally to and from this floating column, just like it scrolls between tiled columns.
Floating windows are only visible while the floating column is in view.
The floating column exists only while the workspace has at least one floating window.

When the floating column is in view, it covers the full width of the view, so horizontal scrolling snaps to it like to any other column.
When you focus a tiled window, the view scrolls back to the tiled column you were on before.
When you focus a floating window, the view scrolls to the floating column.
Use `focus-column-right` from the last tiled column to reach the floating column, and `focus-column-left` from the floating column to go back to the last focused tiled column.
The `focus-column-last` action also goes to the floating column.
When the last floating window closes, the floating column disappears and the view returns to the last focused tiled column.

New windows will automatically float if they have a parent (e.g. dialogs) or if they are fixed size (e.g. splash screens).
To change a window between floating and tiling, you can use the `toggle-window-floating` bind or right click while dragging/moving the window.
You can also use the `open-floating true/false` window rule to either force a window to open as floating, or to disable the automatic floating logic.

Use `switch-focus-between-floating-and-tiling` to switch the focus between the two layouts.
When focused on the floating layout, binds (like `focus-column-right`) will operate on the floating window.

You can precisely position a floating window with a command like `cyri msg action move-floating-window -x 100 -y 200`.
