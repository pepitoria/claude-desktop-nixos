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
installs the app and [what Cowork needs](#what-cowork-needs-from-the-system).

The app is unfree, so the system needs `nixpkgs.config.allowUnfree = true`.

To try the app without installing it (no Cowork):

```bash
nix run github:pepitoria/claude-desktop-nixos
```

## What Cowork needs from the system

Cowork runs its tasks in a virtual machine, so the app package alone isn't
enough. The module sets up everything in this table:

| Needed | Why | Where the app looks |
|---|---|---|
| QEMU | runs the VM | `/usr/bin/qemu-system-x86_64` |
| virtiofsd | shares your files with the VM | `/usr/bin/virtiofsd` |
| OVMF | the VM's UEFI firmware | `/usr/share/OVMF/` |
| `vhost_vsock` kernel module | lets the app talk to the VM | `/dev/vhost-vsock` |

The paths are Debian's and are fixed in the app. NixOS doesn't have them, so the
module creates them as links with `systemd.tmpfiles.rules`.

You have to provide the rest:

- **Hardware virtualization**, turned on in the BIOS/UEFI (Intel VT-x or AMD-V).
  Without it there is no `/dev/kvm`.
- **Read and write access to `/dev/kvm` and `/dev/vhost-vsock`.** NixOS gives
  this to every user by default. If you have restricted it, add your user to the
  `kvm` group.
- **About 7 GB of free space** in your home folder for the VM image, which the
  app downloads to `~/.config/Claude/vm_bundles`.

If you install only the package, without the module, copy those settings from
[`module.nix`](module.nix) into your own config.

To check a machine, run this. Every line should show a file, with no errors:

```bash
ls -lL /dev/kvm /dev/vhost-vsock /usr/bin/qemu-system-x86_64 /usr/bin/virtiofsd /usr/share/OVMF/OVMF_CODE.fd
```

The app starts virtiofsd on `/` with your user's permissions, and then limits
which folders each task can see. That is how the app works, not something this
repo configures.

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

## License

[MIT](LICENSE), for the files in this repo. Claude Desktop itself is Anthropic's
and has its own terms.
