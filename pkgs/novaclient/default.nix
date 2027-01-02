# NovaClient —— DDNet 客户端（预编译 Linux 发布包）。
{
  lib,
  stdenv,
  fetchurl,
  unzip,
  autoPatchelfHook,
  makeWrapper,
  patchelf,
  SDL2,
  freetype,
  libGL,
  curl,
  openssl,
  vulkan-loader,
  libnotify,
  glew,
  libpng,
  zlib,
  wavpack,
  opusfile,
  opus,
  glib,
  dbus,
  libpulseaudio,
  libsecret,
  sqlite,
}:

let
  # 版本与哈希由 nix-repin 从 source.ts 生成。
  source = import ./source.nix { inherit fetchurl stdenv; };
in
stdenv.mkDerivation rec {
  pname = "novaclient";
  inherit (source) version src;

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
    patchelf
    unzip
  ];

  buildInputs = [
    stdenv.cc.cc.lib
    SDL2
    freetype
    libGL
    curl
    openssl
    vulkan-loader
    libnotify
    glew
    libpng
    zlib
    wavpack
    opusfile
    opus
    glib
    dbus
    libpulseaudio
    libsecret
    sqlite
  ];

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  sourceRoot = ".";

  installPhase = ''
        runHook preInstall
        mkdir -p $out/share/novaclient $out/bin $out/share/applications
        cp -r . $out/share/novaclient
        chmod +x $out/share/novaclient/DDNet \
          $out/share/novaclient/DDNet-Server \
          $out/share/novaclient/NovaClient-Training-Host

        # 游戏需要从包含 storage.cfg 和 data/ 的目录启动。
        makeWrapper $out/share/novaclient/DDNet $out/bin/novaclient \
          --run "cd $out/share/novaclient"

        cat > $out/share/applications/novaclient.desktop <<EOF
    [Desktop Entry]
    Name=NovaClient
    Comment=DDNet client
    Exec=$out/bin/novaclient
    Icon=$out/share/novaclient/data/NovaClient/nc_icon.png
    Type=Application
    Categories=Game;
    EOF
        runHook postInstall
  '';

  postInstall = ''
    # 上游按 Ubuntu 的 GLEW 2.2 链接；nixpkgs 提供的是 GLEW 2.3，
    # 替换 DT_NEEDED 后由 autoPatchelfHook 补 RPATH。
    patchelf --replace-needed libGLEW.so.2.2 libGLEW.so.2.3 \
      $out/share/novaclient/DDNet
  '';

  meta = {
    description = "NovaClient — DDNet client with extra features";
    homepage = "https://github.com/theosalessou/NovaClient-Dist";
    license = with lib.licenses; [
      zlib
      ofl
      cc-by-sa-30
    ];
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "novaclient";
  };
}
