# This flake file is community maintained
{
  description = "Cyri: A scrollable-tiling Wayland compositor.";

  inputs.nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";

  outputs =
    {
      self,
      nixpkgs,
    }:
    let
      revision = self.shortRev or self.dirtyShortRev or "unknown";
      cyri-package =
        {
          lib,
          cairo,
          dbus,
          libGL,
          libdisplay-info,
          libinput,
          seatd,
          libxkbcommon,
          libgbm,
          pango,
          pipewire,
          pkg-config,
          rustPlatform,
          systemd,
          wayland,
          installShellFiles,
          copyDesktopItems,
          withDbus ? true,
          withSystemd ? true,
          withScreencastSupport ? true,
          withDinit ? false,
        }:

        rustPlatform.buildRustPackage (finalAttrs: {
          pname = "cyri";
          version = revision;

          src = lib.fileset.toSource {
            root = ./.;
            fileset = lib.fileset.unions [
              ./cyri-config
              ./cyri-ipc
              ./cyri-visual-tests
              ./resources
              ./src
              ./Cargo.toml
              ./Cargo.lock
              ./build.rs
            ];
          };

          postPatch = ''
            patchShebangs resources/cyri-session
            substituteInPlace resources/cyri.service \
              --replace-fail 'ExecStart=cyri' "ExecStart=$out/bin/cyri"
          '';

          cargoLock = {
            # NOTE: This is only used for Git dependencies
            allowBuiltinFetchGit = true;
            lockFile = ./Cargo.lock;
          };

          strictDeps = true;

          nativeBuildInputs = [
            rustPlatform.bindgenHook
            pkg-config
            installShellFiles
            copyDesktopItems
          ];

          buildInputs =
            [
              cairo
              dbus
              libGL
              libdisplay-info
              libinput
              seatd
              libxkbcommon
              libgbm
              pango
              wayland
            ]
            ++ lib.optional (withDbus || withScreencastSupport || withSystemd) dbus
            ++ lib.optional withScreencastSupport pipewire
            # Also includes libudev
            ++ lib.optional withSystemd systemd;

          buildFeatures =
            lib.optional withDbus "dbus"
            ++ lib.optional withDinit "dinit"
            ++ lib.optional withScreencastSupport "xdp-gnome-screencast"
            ++ lib.optional withSystemd "systemd";
          buildNoDefaultFeatures = true;

          # ever since this commit:
          # https://github.com/niri-wm/niri/commit/771ea1e81557ffe7af9cbdbec161601575b64d81
          # cyri now runs an actual instance of the real compositor (with a mock backend) during tests
          # and thus creates a real socket file in the runtime dir.
          # this is fine for our build, we just need to make sure it has a directory to write to.
          preCheck = ''
            export XDG_RUNTIME_DIR="$(mktemp -d)"
          '';

          checkFlags = [
            # These tests require the ability to access a "valid EGL Display", but that won't work
            # inside the Nix sandbox
            "--skip=::egl"
          ];

          postInstall =
            ''
              installShellCompletion --cmd cyri \
                --bash <($out/bin/cyri completions bash) \
                --fish <($out/bin/cyri completions fish) \
                --nushell <($out/bin/cyri completions nushell) \
                --zsh <($out/bin/cyri completions zsh)

              install -Dm644 resources/cyri.desktop -t $out/share/wayland-sessions
              install -Dm644 resources/cyri-portals.conf -t $out/share/xdg-desktop-portal
              install -Dm644 resources/cyri.png -t $out/share/icons/hicolor/256x256/apps
              install -Dm644 resources/cyri.svg -t $out/share/icons/hicolor/scalable/apps
            ''
            + lib.optionalString withSystemd ''
              install -Dm755 resources/cyri-session $out/bin/cyri-session
              install -Dm644 resources/cyri{.service,-shutdown.target} -t $out/lib/systemd/user
            '';

          desktopItems = [ "${finalAttrs.src}/resources/rs.bxt.cyri.desktop" ];

          env = {
            # Force linking with libEGL and libwayland-client so they end up in RPATH and
            # can be discovered by `dlopen()`
            RUSTFLAGS = toString (
              map (arg: "-C link-arg=" + arg) [
                "-Wl,--push-state,--no-as-needed"
                "-lEGL"
                "-lwayland-client"
                "-Wl,--pop-state"
              ]
            );
            CYRI_BUILD_COMMIT = revision;
          };

          passthru = {
            providedSessions = [ "cyri" ];
          };

          meta = {
            description = "Scrollable-tiling Wayland compositor";
            homepage = "https://github.com/ekahPruthvi/cyri";
            license = lib.licenses.gpl3Only;
            mainProgram = "cyri";
            platforms = lib.platforms.linux;
          };
        });

      inherit (nixpkgs) lib;
      # Support all Linux systems that the nixpkgs flake exposes
      systems = lib.intersectLists lib.systems.flakeExposed lib.platforms.linux;

      forAllSystems = lib.genAttrs systems;
      nixpkgsFor = forAllSystems (system: nixpkgs.legacyPackages.${system});
    in
    {
      checks = forAllSystems (system: {
        # We use the debug build here to save a bit of time
        inherit (self.packages.${system}) cyri-debug;
      });

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgsFor.${system};
          rustfmt' = pkgs.rustfmt.override { asNightly = true; };
          inherit (self.packages.${system}) cyri;
        in
        {
          default = pkgs.mkShell {
            packages = builtins.attrValues {
              inherit (pkgs)
                rustc
                cargo
                clippy
                cargo-insta
                ;
              inherit rustfmt';
            };

            nativeBuildInputs = [
              pkgs.rustPlatform.bindgenHook
              pkgs.pkg-config
              pkgs.wrapGAppsHook4 # For `cyri-visual-tests`
            ];

            buildInputs = cyri.buildInputs ++ [
              pkgs.libadwaita # For `cyri-visual-tests`
            ];

            env = {
              # WARN: Do not overwrite this variable in your shell!
              # It is required for `dlopen()` to work on some libraries; see the comment
              # in the package expression
              #
              # This should only be set with `RUSTFLAGS="$RUSTFLAGS -C your-flags"`
              RUSTFLAGS = cyri.RUSTFLAGS;
            };
          };
        }
      );

      formatter = forAllSystems (system: nixpkgsFor.${system}.nixfmt-rfc-style);

      packages = forAllSystems (
        system:
        let
          cyri = nixpkgsFor.${system}.callPackage cyri-package { };
        in
        {
          inherit cyri;

          # NOTE: This is for development purposes only
          #
          # It is primarily to help with quickly iterating on
          # changes made to the above expression - though it is
          # also not stripped in order to better debug cyri itself
          cyri-debug = cyri.overrideAttrs (
            newAttrs: oldAttrs: {
              pname = oldAttrs.pname + "-debug";

              cargoBuildType = "debug";
              cargoCheckType = newAttrs.cargoBuildType;

              dontStrip = true;
            }
          );

          default = cyri;
        }
      );

      overlays.default = final: _: {
        cyri = final.callPackage cyri-package { };
      };
    };
}
