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

  # 便于本地用已下载的 deb 覆盖。
  # 不能叫 src：callPackage 会把 nixpkgs 里同名的 src 包塞进来。
  deb ? null,
}:

let
  version = "2.3.0";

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
  inherit version;

  src =
    if deb != null then
      deb
    else
      fetchurl {
        url = "https://github.com/deadlock-mod-manager/deadlock-mod-manager/releases/download/v${version}/Deadlock.Mod.Manager_${version}_amd64.deb";
        hash = "sha256-LP5Apu9X67MGp450WNrWx9ICHOd1NjH42JhehpFZH5Q=";
      };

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
