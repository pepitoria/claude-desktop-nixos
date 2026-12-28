# claude-desktop-nixos

Claude Desktop for NixOS (x86_64), including Cowork. Unofficial: not made or
supported by Anthropic.

This repo only holds the packaging recipe. The app is downloaded from
Anthropic's apt repository during the build, checked against a pinned hash, and
not modified beyond what it needs to start on NixOS.

## Install

In your system's `flake.nix`:

```nix
inputs.claude-desktop = {
  url = "github:pepitoria/claude-desktop-nixos";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

Then add `claude-desktop.nixosModules.default` to the system's `modules`. It
installs the app and what Cowork's VM needs: QEMU, virtiofsd and OVMF at the
Debian paths the app looks in, plus the `vhost_vsock` kernel module.

The app is unfree, so the system needs `nixpkgs.config.allowUnfree = true`.
Your user should be in the `kvm` group.

To try the app without installing it (no Cowork):

```bash
nix run github:pepitoria/claude-desktop-nixos
```

## Update

In this repo, move to Anthropic's newest version, test, commit and push:

```bash
scripts/update.sh
nix run .
```

Then on each machine:

```bash
nix flake update claude-desktop
nixos-rebuild switch --flake .
```

## Login doesn't return to the app

The browser hands the login back through a `claude://` link. If another program
has claimed those links, give them back to the app:

```bash
gio mime x-scheme-handler/claude com.anthropic.Claude.desktop
```
