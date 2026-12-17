{
  description = "Charoite's Rust toolchain: one rustc with the std of every target the apps build for";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    fenix = {
      url = "github:nix-community/fenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, fenix, ... }:
    let
      # fusion's flox options.systems.
      systems = [ "aarch64-darwin" "aarch64-linux" "x86_64-linux" ];
      # Raise both together: the channel and its manifest's hash.
      channel = { channel = "1.98.1"; sha256 = "sha256-p8h3Sl/YRByZfZTAKXdsvF6xEenXKrXSVvpphmZENH4="; };
      # iOS links only on macOS (Xcode's SDK), so only macOS gets its std.
      targets = system:
        [ "wasm32-unknown-unknown" "aarch64-linux-android" "x86_64-linux-android" ]
        ++ nixpkgs.lib.optionals (nixpkgs.lib.hasSuffix "darwin" system)
          [ "aarch64-apple-ios" "aarch64-apple-ios-sim" ];
    in {
      packages = nixpkgs.lib.genAttrs systems (system:
        let
          f = fenix.packages.${system};
          host = f.toolchainOf channel;
        in {
          default = f.combine (
            [
              host.rustc
              host.cargo
              host.clippy
              host.rustfmt
              host.rust-src
              host.rust-std
              host.rust-analyzer
            ]
            ++ map (t: (f.targets.${t}.toolchainOf channel).rust-std) (targets system)
          );
        });
    };
}
