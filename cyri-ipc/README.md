# cyri-ipc

Types and helpers for interfacing with the [cyri](https://github.com/ekahPruthvi/cyri) Wayland compositor.

## Backwards compatibility

This crate follows the cyri version.
It is **not** API-stable in terms of the Rust semver.
In particular, expect new struct fields and enum variants to be added in patch version bumps.

Use an exact version requirement to avoid breaking changes:

```toml
[dependencies]
cyri-ipc = "=26.12.4"
```
