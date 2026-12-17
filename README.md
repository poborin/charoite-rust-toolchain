# charoite-rust-toolchain

One Rust toolchain for Charoite's flox environment: rustc, cargo, clippy,
rustfmt, rust-src and rust-analyzer at one version, with the standard library
of every target the apps build for:

- the host (`aarch64-darwin`, `aarch64-linux`, `x86_64-linux`);
- `wasm32-unknown-unknown`;
- `aarch64-apple-ios`, `aarch64-apple-ios-sim` (macOS only: iOS links with Xcode);
- `aarch64-linux-android`, `x86_64-linux-android`.

nixpkgs' `rustc` can't have targets added, so this is
[fenix](https://github.com/nix-community/fenix)'s toolchain, combined. The
binaries are the Rust project's own, from `static.rust-lang.org`.

It's installed by a flake descriptor in the flox manifest, at a commit of
this repo:

```toml
rust-toolchain.flake = "github:poborin/charoite-rust-toolchain/<rev>"
```

## Changing it

- **A version:** set `channel` and its manifest's `sha256` in `flake.nix`.
  Build with the old hash and copy the one Nix reports:
  `nix build .#default` → `got: sha256-…`.
- **A target:** add it to `targets`.
- Then `nix flake update` if fenix itself needs a newer revision, commit, and
  raise the rev in the manifest.
