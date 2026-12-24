This is a checklist of things to release a new cyri version.

Cyri uses `year.month.patch` versioning, for example `26.12.4`.
When making a patch release, append the patch number like `26.12.5`.

## Prepare the release notes

Plan for a few days of work, this usually takes a while.

During this process, also check:

- that all additions are marked with "next release" on the wiki,
- if anything needs updating in `README.md`.

## Bump version

We use `year.month.patch` versioning.
If the month contains a leading zero, drop it from the crate version (Cargo requirement).

You can use the command from [cargo-edit](https://github.com/killercup/cargo-edit):

```
cargo set-version 26.12.0
```

Then, manually update version in:

- `[package.metadata.generate-rpm]` in Cargo.toml
- Dependency example in `cyri-ipc/README.md`
- Dependency example in `cyri-ipc/src/lib.rs`

Do a full text search for the old version to make sure there are no other places.

## Replace all "Since: next release" mentions

Do a full text search for `next release`, replace everything with the new version number.

## Build, test, push, and have the CI run

Run all tests:

```
RUN_SLOW_TESTS=1 cargo test --release --all
```

- Run `cargo package -p cyri-ipc` and make sure it succeeds.
- Make sure the CI passes.
- Make sure the cyri-git COPR build passes.

## Trigger the "Prepare release" workflow on GitHub Actions

Set the "Public version" input to a version like `26.12.4`.

This workflow will:

- do some pre-release checks like grepping the wiki for "next version",
- make a vendored dependency archive,
- build and test cyri with that dependency archive,
- draft a new GitHub release with the archive attached.
It will NOT override an existing draft release with the same name so the release notes are safe.

Make sure it succeeds and grab the vendored dependency archive that it produces.

## Update the cyri COPR spec, update licenses in .spec.rpkg

You can grab the previous spec from the last build in the COPR package for cyri.

- Update version global to the new release version, for example `26.12.4`.
- Update commit global to the commit hash corresponding to the release commit.
You can use `git rev-parse HEAD`.
- Reset the `Release:` number to 1 if it was higher.

To run a test build, you can download the vendored dependency archive from the last step.
Comment/uncomment `Source:` and `%autosetup` lines accordingly.

Download the source files:

```
spectool -g cyri.spec
```

Build RPMs:

```
fedpkg --release 44 mockbuild
```

During the build, it will print the list of licenses.
Update it in both the COPR spec and in `cyri.spec.rpkg` accordingly.

If you had to update `cyri.spec.rpkg` and therefore make another commit to the cyri repo, make sure to update the commit hash in the COPR spec again.

Revert any temporary changes that you did to the COPR spec for local testing.

## Create and push the release git tag

The tag starts with a `v`:

```
git tag -am "v26.12.4 release" v26.12.4
git push origin v26.12.4
```

While you can let GitHub create the tag automatically upon creating the release, this is not recommended.
GitHub creates a *lightweight* tag, but we want an annotated tag that plays better with various tooling.

## Publish the release on GitHub

- Either upload the vendored dependencies file to your draft release with the release notes, or move the release notes to the GitHub-created release (the difference is that it's attributed to github-actions).
- Set the tag to `v26.12.4`.
- Set the release title to `v26.12.4`.
- Check "Create a discussion for this release".

## Publish the cyri-ipc crate

```
cargo publish -p cyri-ipc
```

## Kick off the COPR build

Upload on the web or:

```
copr-cli build cyri cyri.spec
```

## Announce the release

Announce the release in the project chat rooms and on social media.

## Update wayland.app protocol data

- Install [wlprobe](https://github.com/PolyMeilex/wlprobe).
- Clone https://github.com/vially/wayland-explorer.
- Generate data:

    ```
    wlprobe > ./src/data/compositors/cyri.json
    ```

- Manually add `"version": "26.12"`, then clean up the diff from unrelated changes, for example:
    - The number of `wl_output`s will change depending on how many monitors you have connected.
    - The number of `wp_drm_lease_device_v1` will change depending on your number of GPUs.
    - `org_kde_kwin_server_decoration_manager` and `zxdg_decoration_manager_v1` will only appear with `prefer-no-csd`.
- Create a pull request.
