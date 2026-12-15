# WE-Proton —— WeGame 用的 GE-Proton 改版（预构建二进制）。
# 用 mkProtonBinDerivation 包成 Steam 的 compatibility tool。
{
  lib,
  mkProtonBinDerivation,
  fetchzip,
}:
mkProtonBinDerivation (finalAttrs: {
  pname = "we-proton-bin";
  version = "ge11-14-34";

  # Steam 里显示的名字。
  steamDisplayName = "WE-Proton";

  variants."x86_64-linux" = {
    toolName = "we-proton-${finalAttrs.version}";
    src = fetchzip {
      url = "https://github.com/SHORiN-KiWATA/we-proton/releases/download/we-proton-${finalAttrs.version}/we-proton-${finalAttrs.version}.tar.xz";
      hash = "sha256-cxQxm1gmDZ8zPv3Nq2fW+rgLxANEcyMVvY4apZltQFw=";
    };
  };

  meta = {
    description = "WE-Proton — 给 WeGame 用的 GE-Proton 改版";
    homepage = "https://github.com/SHORiN-KiWATA/we-proton";
    license = lib.licenses.bsd3;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
