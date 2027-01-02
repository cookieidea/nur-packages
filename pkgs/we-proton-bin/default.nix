# WE-Proton —— WeGame 用的 GE-Proton 改版（预构建二进制）。
# 用 mkProtonBinDerivation 包成 Steam 的 compatibility tool。
{
  lib,
  stdenv,
  stdenvNoCC,
  fetchurl,
  mkProtonBinDerivation,
}:
let
  # 版本与哈希由 nix-repin 从 source.ts 生成。
  source = import ./source.nix { inherit fetchurl stdenv; };

  # mkProtonBinDerivation 需要已经解包的目录（内部 dontUnpack = true），
  # 这里先把 release 的 tar.xz 解出来。
  unpacked = stdenvNoCC.mkDerivation {
    name = "we-proton-${source.version}-unpacked";
    inherit (source) src;
    dontConfigure = true;
    dontBuild = true;
    installPhase = ''
      runHook preInstall
      mkdir -p $out
      cp -a . $out/
      runHook postInstall
    '';
  };
in
mkProtonBinDerivation (finalAttrs: {
  pname = "we-proton-bin";
  inherit (source) version;

  # Steam 里显示的名字。
  steamDisplayName = "WE-Proton";

  variants."x86_64-linux" = {
    toolName = "we-proton-${finalAttrs.version}";
    src = unpacked;
  };

  meta = {
    description = "WE-Proton — 给 WeGame 用的 GE-Proton 改版";
    homepage = "https://github.com/SHORiN-KiWATA/we-proton";
    license = lib.licenses.bsd3;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
