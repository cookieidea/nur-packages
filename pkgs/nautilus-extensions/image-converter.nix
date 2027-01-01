# Nautilus Image Converter（GTK4）。
{ pkgs }:
let
  # 版本与哈希由 nix-repin 从 source.ts 生成。
  source = pkgs.callPackage ./source.nix { };
in
pkgs.stdenv.mkDerivation rec {
  pname = "nautilus-image-converter";
  version = "unstable-${source.date}";
  inherit (source) src;

  nativeBuildInputs = with pkgs; [
    meson
    ninja
    pkg-config
    gettext
  ];

  buildInputs = with pkgs; [
    gtk4
    glib
    nautilus
  ];

  # 扩展装进自身输出的 extensions-4；运行时 magick/identify 由
  # nautilus-with-extensions 的 PATH 提供（0.6.0 起上游改用 PATH 查找）。
  postPatch = ''
    substituteInPlace meson.build --replace-fail \
      "nautilus_extension_dir = libnautilus_extension.get_pkgconfig_variable('extensiondir')" \
      "nautilus_extension_dir = join_paths(get_option('prefix'), 'lib', 'nautilus', 'extensions-4')"
  '';

  # 中文翻译。
  postInstall = ''
    mkdir -p $out/share/locale/zh_CN/LC_MESSAGES
    msgfmt -o $out/share/locale/zh_CN/LC_MESSAGES/nautilus-image-converter.mo \
      ${./zh_CN.po}
  '';

  meta = with pkgs.lib; {
    description = "Nautilus extension to resize, rotate, convert and compress images (GTK4)";
    homepage = "https://github.com/Ameen-Sha-Cheerangan/nautilus-image-converter-gnome43plus";
    license = licenses.gpl2Plus;
    platforms = platforms.linux;
  };
}
