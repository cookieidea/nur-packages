# Deadlock Mod Manager（Tauri + React）。上游只发 deb/rpm/flatpak，
# 这里解包 deb 后 autoPatchelf 修依赖，再用 wrapper 补运行时库路径。
{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  makeWrapper,

  gtk3,
  webkitgtk_4_1,
  libsoup_3,
  glib,
  gdk-pixbuf,
  cairo,
  dbus,
  openssl,
}:

let
  # 版本与哈希由 nix-repin 从 source.ts 生成。
  source = import ./source.nix { inherit fetchurl stdenv; };

  runtimeLibs = [
    gtk3
    webkitgtk_4_1
    libsoup_3
    glib
    gdk-pixbuf
    cairo
    dbus
    openssl
  ];
in
stdenv.mkDerivation {
  pname = "deadlock-mod-manager";
  inherit (source) version src;

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = runtimeLibs ++ [ stdenv.cc.cc.lib ];

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb --fsys-tarfile "$src" | tar -x --no-same-owner
    runHook postUnpack
  '';

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out"
    cp -r usr/* "$out/"

    runHook postInstall
  '';

  postFixup = ''
    wrapProgram "$out/bin/deadlock-mod-manager" \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibs}"
  '';

  meta = {
    description = "Deadlock Mod Manager — 给 Valve 的 Deadlock 装 MOD 的管理器";
    homepage = "https://github.com/deadlock-mod-manager/deadlock-mod-manager";
    license = lib.licenses.gpl3Only;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "deadlock-mod-manager";
  };
}
