{
  lib,
  stdenv,
  fetchurl,
  buildPythonPackage,
  vapoursynth,
  setuptools,
}:

let
  # 版本与哈希由 nix-repin 从 source.ts 生成。
  source = import ./source.nix { inherit fetchurl stdenv; };
in
buildPythonPackage rec {
  pname = "k7sfunc";
  inherit (source) version src;
  pyproject = true;

  build-system = [ setuptools ];

  propagatedBuildInputs = [ vapoursynth ];

  doCheck = false;

  postPatch = ''
    # k7sfunc 1.8.1：RIFE_STD 在设置 skip 前读取它，导致 UnboundLocalError。
    substituteInPlace k7sfunc/mod_memc.py \
      --replace-fail $'\t_check_plugin(func_name, "rife")\n\tif skip :' $'\t_check_plugin(func_name, "rife")\n\tskip = turbo == 2\n\tif skip :'
  '';

  meta = with lib; {
    description = "VapourSynth video processing functions optimized for media players";
    homepage = "https://github.com/hooke007/K7sfunc";
    license = licenses.mit;
  };
}
