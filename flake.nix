{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      inherit (nixpkgs) lib;
      systems = [ "x86_64-linux" ];
      eachSystems = lib.genAttrs systems;
      pkgsFor =
        system:
        import nixpkgs {
          inherit system;
          overlays = [ self.overlays.default ];
        };

      version = with builtins; (fromTOML (readFile ./Cargo.toml)).package.version;
      revision = self.shortRev or self.dirtyShortRev or "unknown";
      mpdris2-rs-package =
        {
          lib,
          rustPlatform,
        }:
        rustPlatform.buildRustPackage (finalAttrs: {
          pname = "mpdris2-rs";
          version = "${version}-unstable-${revision}";

          src = lib.fileset.toSource {
            root = ./.;
            fileset = lib.fileset.unions [
              ./src
              ./misc
              ./Cargo.toml
              ./Cargo.lock
            ];
          };

          cargoLock.lockFile = ./Cargo.lock;

          postPatch = ''
            substituteInPlace misc/mpdris2-rs.service --replace-fail "/usr/local" "$out"
          '';

          postInstall = ''
            mkdir -p $out/lib/systemd/user
            cp misc/mpdris2-rs.service $out/lib/systemd/user
          '';

          meta = {
            description = "Exposing MPRIS V2.2 D-Bus interface for MPD";
            homepage = "https://github.com/lithon0lne/mpdris2-rs";
            changelog = "https://github.com/lithon0lne/mpdris2-rs/blob/${version}/Changes.md";
            license = lib.licenses.gpl3Plus;
            mainProgram = "mpdris2-rs";
            platforms = systems;
          };
        });
    in
    {
      overlays.default = final: _: {
        mpdris2-rs = final.callPackage mpdris2-rs-package { };
      };
      packages = eachSystems (
        system:
        let
          pkgs = pkgsFor system;
        in
        {
          default = pkgs.mpdris2-rs;
          mpdris2-rs = pkgs.mpdris2-rs;
        }
      );
      devShells = eachSystems (
        system:
        let
          pkgs = pkgsFor system;
        in
        {
          default = pkgs.mkShellNoCC {
            packages = with pkgs; [
              cargo
              clang
              rustfmt
            ];
          };
        }
      );
    };
}
