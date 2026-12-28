# Claude Desktop, repackaged from Anthropic's official .deb. The app itself is
# unmodified: only the ELF interpreter/rpath are patched, plus a wrapper.
# To update, run scripts/update.sh.
{
  lib, stdenv, fetchurl, dpkg, autoPatchelfHook, makeWrapper, wrapGAppsHook3,
  alsa-lib, at-spi2-core, bubblewrap, cairo, cups, dbus, expat, glib, gtk3,
  libayatana-appindicator, libcap_ng, libdrm, libgbm, libglvnd, libnotify,
  libpulseaudio, libseccomp, libsecret, libuuid, libva, libxkbcommon, nspr, nss,
  pango, pipewire, socat, systemd, vulkan-loader, wayland, xdg-utils,
  libx11, libxcb, libxcomposite, libxdamage, libxext, libxfixes, libxrandr, libxtst,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "claude-desktop";
  version = "20.3155.2";

  src = fetchurl {
    url = "https://downloads.claude.ai/claude-desktop/apt/stable/pool/main/c/claude-desktop/claude-desktop_${finalAttrs.version}_amd64.deb";
    sha256 = "e99991bef3885b50237c0abd65259d2c501f1d4f86638efc708320f0e9dbcdd0";
  };

  nativeBuildInputs = [ dpkg autoPatchelfHook makeWrapper wrapGAppsHook3 ];

  buildInputs = [
    alsa-lib at-spi2-core cairo cups dbus expat glib gtk3 libcap_ng libdrm
    libgbm libseccomp libuuid libxkbcommon nspr nss pango pipewire
    stdenv.cc.cc.lib systemd
    libx11 libxcb libxcomposite libxdamage libxext libxfixes libxrandr libxtst
  ];

  # Loaded with dlopen, so autoPatchelf can't discover them.
  runtimeDependencies = map lib.getLib [
    libayatana-appindicator libglvnd libnotify libpulseaudio libsecret libva
    pipewire systemd vulkan-loader wayland
  ];

  # --no-same-permissions: the sandbox can't create the setuid chrome-sandbox.
  # Chromium uses unprivileged user namespaces instead, as elsewhere on NixOS.
  unpackPhase = ''
    runHook preUnpack
    dpkg-deb --fsys-tarfile $src | tar -x --no-same-permissions --no-same-owner
    runHook postUnpack
  '';

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  dontWrapGApps = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib $out/share/mime/packages
    cp -a usr/lib/claude-desktop $out/lib/
    cp -a usr/share/{applications,icons,pixmaps,doc} $out/share/
    cp $out/lib/claude-desktop/resources/linux-mime/*.xml $out/share/mime/packages/
    runHook postInstall
  '';

  # PATH is a suffix so the user's own tools win in the app's terminal.
  # Electron doesn't recognise Hyprland as a desktop, so it has to be told to use
  # GNOME Keyring; otherwise saved SSH passwords and extension secrets don't work.
  postFixup = ''
    makeWrapper $out/lib/claude-desktop/claude-desktop $out/bin/claude-desktop \
      "''${gappsWrapperArgs[@]}" \
      --suffix PATH : ${lib.makeBinPath [ bubblewrap glib socat xdg-utils ]} \
      --add-flags "--password-store=gnome-libsecret"
  '';

  meta = {
    description = "Claude desktop app (official Linux beta)";
    homepage = "https://claude.ai";
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" ];
    mainProgram = "claude-desktop";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
