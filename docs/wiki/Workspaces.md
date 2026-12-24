### Overview

Each monitor has exactly two fixed workspaces arranged vertically:

- **Workspace 1** is the top workspace and holds floating windows by default.
- **Workspace 2** is the bottom workspace and holds tiled and fullscreen windows by default.

Workspaces are per monitor.
Each monitor keeps its own workspace 1 and workspace 2, and its own windows, floating layout, and scrolling strip.

New floating windows open in workspace 1.
New tiled and fullscreen windows open in workspace 2.
Dialogs with a parent window open in their parent's workspace.
Switching a window between floating and tiled moves it to the matching workspace, except dialogs, which stay with their parent.
You can also move windows and columns between the two workspaces with `move-window-to-workspace` and `move-column-to-workspace`.

Workspaces are unnamed by default.
Workspaces cannot be created, removed, reordered, or moved between monitors.
The config `workspace {}` blocks are ignored, and named workspaces and dynamic workspaces are not supported.

### Switching workspaces

Use `focus-workspace-down` and `focus-workspace-up` to switch between the two workspaces on the focused monitor.
By default these are bound to <kbd>Mod</kbd><kbd>U</kbd>/<kbd>I</kbd> and <kbd>Mod</kbd><kbd>PageDown</kbd>/<kbd>PageUp</kbd>.

You can also switch to a workspace by index:

```kdl
binds {
    Mod+1 { focus-workspace 1; }
    Mod+2 { focus-workspace 2; }
}
```

Only indices 1 and 2 exist on each monitor.
Trying to focus a higher index selects workspace 2.
`focus-workspace-previous` switches back to the previous workspace.

`focus-workspace-down` and `focus-workspace-up` switch between workspace 1 and workspace 2 only.
They do not move focus between floating and tiled windows inside the same workspace.
Use `switch-focus-between-floating-and-tiling` for that.

### Moving windows and columns

`move-column-to-workspace` and `move-window-to-workspace` accept index 1 or index 2:

```kdl
binds {
    Mod+Ctrl+1 { move-column-to-workspace 1; }
    Mod+Ctrl+2 { move-column-to-workspace 2; }
    Mod+Ctrl+Page_Down { move-column-to-workspace-down; }
    Mod+Ctrl+Page_Up { move-column-to-workspace-up; }
}
```

`move-window-to-workspace-down` and `move-window-to-workspace-up` move the focused window to the other workspace.

Workspace reordering actions (`move-workspace-up`, `move-workspace-down`, `move-workspace-to-index`, and the `move-workspace-to-monitor-*` actions) have no effect.
Actions that move a window or column to a new workspace also have no effect, because no workspace can be created.

### Layouts on the two workspaces

Each workspace has its own scrolling layout and its own floating layout.
By default, workspace 1 is where floating windows live and workspace 2 is where tiled columns live.
Dialogs can put a floating window in the same workspace as their tiled parent.
A workspace can contain both tiled columns and floating windows after you move them there manually.

See [Floating Windows](./Floating-Windows.md) for how floating windows and the floating column work.
