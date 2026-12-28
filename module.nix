# Installs Claude Desktop system-wide, plus the host support Cowork needs.
# Importing the module is enough; there are no options to set.
{ pkgs, ... }:

{
  environment.systemPackages = [ (pkgs.callPackage ./package.nix { }) ];

  # Cowork runs its tasks in a QEMU VM and looks for these files at fixed
  # Debian paths.
  boot.kernelModules = [ "vhost_vsock" ];
  systemd.tmpfiles.rules = [
    "L+ /usr/bin/qemu-system-x86_64 - - - - ${pkgs.qemu_kvm}/bin/qemu-system-x86_64"
    "L+ /usr/bin/virtiofsd - - - - ${pkgs.virtiofsd}/bin/virtiofsd"
    "L+ /usr/share/OVMF/OVMF_CODE.fd - - - - ${pkgs.OVMF.fd}/FV/OVMF_CODE.fd"
    "L+ /usr/share/OVMF/OVMF_VARS.fd - - - - ${pkgs.OVMF.fd}/FV/OVMF_VARS.fd"
  ];
}
