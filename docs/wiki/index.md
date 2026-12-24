<div class="retro-hero">
  <div class="retro-hero__text">
    <p class="retro-kicker">// cascading compositor</p>
    <h1>cyri.</h1>
    <p>Windows live in columns on an endless strip. Open a window, and nothing else resizes. Every monitor keeps its own strip and its own workspaces.</p>
    <a class="retro-btn" href="Getting-Started.html">Get started</a>
  </div>
  <div class="retro-hero__art">
    <img src="_assets/icons/logo.svg" alt="cyri logo">
  </div>
</div>

<div class="retro-quicklinks">
  <a class="retro-quicklink" href="Getting-Started.html"><span>Getting started</span><span>&#8599;</span></a>
  <a class="retro-quicklink" href="Configuration%3A-Introduction.html"><span>Configuration</span><span>&#8599;</span></a>
  <a class="retro-quicklink" href="Workspaces.html"><span>Workspaces</span><span>&#8599;</span></a>
  <a class="retro-quicklink" href="Name-and-Logo.html"><span>Name and Logo</span><span>&#8599;</span></a>
</div>

## Explore the docs

<div class="retro-cards">
  <a class="retro-card" href="Getting-Started.html">
    <div class="retro-card__bar"><span class="retro-dots"><i></i><i></i></span><span>getting-started.md</span></div>
    <div class="retro-card__body">
      <h3>Getting Started</h3>
      <p>Build and install cyri, start a session, and make your first config. Find the setup steps and files you need.</p>
      <span class="retro-card__btn">View page</span>
    </div>
  </a>
  <a class="retro-card" href="Workspaces.html">
    <div class="retro-card__bar"><span class="retro-dots"><i></i><i></i></span><span>workspaces.md</span></div>
    <div class="retro-card__body">
      <h3>Workspaces</h3>
      <p>Learn how each monitor uses two fixed workspaces: workspace 1 for floating windows and workspace 2 for tiled windows.</p>
      <span class="retro-card__btn">View page</span>
    </div>
  </a>
  <a class="retro-card" href="Configuration%3A-Introduction.html">
    <div class="retro-card__bar"><span class="retro-dots"><i></i><i></i></span><span>configuration.md</span></div>
    <div class="retro-card__body">
      <h3>Configuration</h3>
      <p>Set up key bindings, layout, window rules, animations, and more in one KDL config file.</p>
      <span class="retro-card__btn">View page</span>
    </div>
  </a>
  <a class="retro-card" href="Floating-Windows.html">
    <div class="retro-card__bar"><span class="retro-dots"><i></i><i></i></span><span>floating-windows.md</span></div>
    <div class="retro-card__body">
      <h3>Floating Windows</h3>
      <p>Move windows out of the strip and place them freely. Set floating rules and cascade new windows.</p>
      <span class="retro-card__btn">View page</span>
    </div>
  </a>
</div>

## About

cyri is a cascading compositor built around scrollable tiling.
Windows are arranged in columns on an infinite strip going to the right.
Every monitor has its own separate window strip, so windows never overflow onto an adjacent monitor.
Each monitor also has two fixed workspaces: workspace 1 for floating windows and workspace 2 for tiled windows.
Floating windows open in a cascade and live in their own floating column at the right end of the strip.

<table class="retro-screenshots">
  <tr>
    <td colspan="2" align="center"><img src="_assets/screenshots/notification.png" alt="Notification bar"></td>
  </tr>
  <tr>
    <td align="center"><img src="_assets/screenshots/show-desktop.png" alt="Show desktop"></td>
    <td align="center"><img src="_assets/screenshots/cascading.png" alt="Cascading windows"></td>
  </tr>
</table>

Cyri is based on [niri](https://github.com/YaLTeR/niri) by [YaLTeR](https://github.com/YaLTeR).

Check out the [configuration introduction](Configuration:-Introduction.md) to start customizing,
or read the [design principles](Development:-Design-Principles.md) to see how cyri works.
