{ pkgs, self, ... }:
let
  # The release workflow writes nix/version into the commit that the latest tag names.
  version =
    if builtins.pathExists ./version then
      pkgs.lib.trim (builtins.readFile ./version)
    else
      "0.0.0-${self.sourceInfo.shortRev or (self.sourceInfo.dirtyShortRev or "dirty")}";

  # github: flakes omit submodules, so fetch ffmpeg-statigo at the commit that
  # third_party/ffmpeg-statigo pins, and the static library that its
  # lib.Version selects.
  ffmpeg-statigo = pkgs.fetchFromGitHub {
    owner = "linuxmatters";
    repo = "ffmpeg-statigo";
    rev = "be64a644da808f433d03b56b24b7d094ec39f3c5";
    hash = "sha256-U+QYeX6ws02k1kQp8vsxM9K1lmv2IUGsg3RFLGz9aFQ=";
  };
  libraries = {
    x86_64-linux = {
      target = "linux-amd64";
      hash = "sha256-5mOdqEufHJHEF3ZVipeo3D/zSLR233HLWCs4crtq9dQ=";
    };
    aarch64-linux = {
      target = "linux-arm64";
      hash = "sha256-iWIkrPz+h1Dq01ngBKlOzthRkJcZd66p7FcZnsHlsJ0=";
    };
  };
  library = libraries.${pkgs.stdenv.hostPlatform.system} or libraries.x86_64-linux;
  libffmpeg = pkgs.runCommand "libffmpeg-8.1.3.0-${library.target}" { } ''
    mkdir -p $out
    tar -xzf ${
      pkgs.fetchurl {
        url = "https://github.com/linuxmatters/ffmpeg-statigo/releases/download/lib-8.1.3.0/ffmpeg-${library.target}.tar.gz";
        inherit (library) hash;
      }
    } -C $out
  '';

  isx86_64 = pkgs.stdenv.hostPlatform.isx86_64;
  driverLibPath =
    pkgs.lib.optionalString isx86_64 "${pkgs.vpl-gpu-rt}/lib:${pkgs.intel-media-driver}/lib:"
    + "${pkgs.vulkan-loader}/lib";

  # Expose NixOS GPU driver libraries and ICDs to the installed binary while
  # preserving user overrides and leaving non-NixOS hosts untouched.
  nixosDriverWrapper = ''
    _jive_nixos=0
    if [ "''${TAILOR_NIXOS_DRIVERS-}" != 0 ] && [ -r /etc/os-release ]; then
      while IFS= read -r _jive_line || [ -n "$_jive_line" ]; do
        case "$_jive_line" in
          ID=nixos|ID=\"nixos\"|ID=\'nixos\')
            _jive_nixos=1
            break
            ;;
        esac
      done < /etc/os-release
      unset _jive_line
    fi
    if [ "$_jive_nixos" = 1 ]; then
      _jive_ld="${driverLibPath}"
      if [ -d /run/opengl-driver/lib ]; then
        _jive_ld="$_jive_ld:/run/opengl-driver/lib"
      fi
      export LD_LIBRARY_PATH="''${LD_LIBRARY_PATH:+$LD_LIBRARY_PATH:}$_jive_ld"
      unset _jive_ld
  ''
  + pkgs.lib.optionalString isx86_64 ''
      if [ "''${ONEVPL_SEARCH_PATH+x}" != x ]; then
        export ONEVPL_SEARCH_PATH="${pkgs.vpl-gpu-rt}/lib"
      fi
      if [ "''${LIBVA_DRIVERS_PATH+x}" != x ]; then
        if [ -d /run/opengl-driver/lib/dri ]; then
          export LIBVA_DRIVERS_PATH="/run/opengl-driver/lib/dri:${pkgs.intel-media-driver}/lib/dri"
        else
          export LIBVA_DRIVERS_PATH="${pkgs.intel-media-driver}/lib/dri"
        fi
      fi
  ''
  + pkgs.lib.optionalString (!isx86_64) ''
      if [ "''${LIBVA_DRIVERS_PATH+x}" != x ] && [ -d /run/opengl-driver/lib/dri ]; then
        export LIBVA_DRIVERS_PATH="/run/opengl-driver/lib/dri"
      fi
  ''
  + ''
      if [ "''${VK_DRIVER_FILES+x}" != x ] && [ -d /run/opengl-driver/share/vulkan/icd.d ]; then
        _jive_icds=""
        for _jive_icd in /run/opengl-driver/share/vulkan/icd.d/*.json; do
          if [ -f "$_jive_icd" ] && [ -r "$_jive_icd" ]; then
            _jive_icds="''${_jive_icds:+$_jive_icds:}$_jive_icd"
          fi
        done
        if [ -n "$_jive_icds" ]; then
          export VK_DRIVER_FILES="$_jive_icds"
        fi
        unset _jive_icds _jive_icd
      fi
    fi
    unset _jive_nixos
  '';
in
pkgs.buildGo126Module {
  pname = "jive-visualiser";
  inherit version;
  src = self;
  # Build from the module cache, so cgo reads the headers in the replaced
  # ffmpeg-statigo directory.
  proxyVendor = true;
  vendorHash = "sha256-5A2duYPZ1BNGDdjReEE67CexiyOPEg+oyBuW17vMBJM=";
  subPackages = [ "cmd/jive-visualiser" ];
  nativeBuildInputs = [ pkgs.makeWrapper ];
  # Link libffmpeg.a from the store, because the sandbox cannot download it.
  env = {
    CGO_ENABLED = 1;
    CGO_LDFLAGS = "-L${libffmpeg}/${builtins.replaceStrings [ "-" ] [ "_" ] library.target}";
  };
  postPatch = ''
    mkdir -p third_party
    rm -rf third_party/ffmpeg-statigo
    cp -r ${ffmpeg-statigo} third_party/ffmpeg-statigo
    chmod -R u+w third_party/ffmpeg-statigo
  '';
  ldflags = [
    "-s"
    "-w"
    "-X main.version=${version}"
  ];
  postInstall = ''
    wrapProgram "$out/bin/jive-visualiser" \
      --run ${pkgs.lib.escapeShellArg nixosDriverWrapper}
  '';
  meta = {
    description = "Spin your podcast .wav into a groovy MP4 visualiser with spring-driven real-time audio frequencies";
    homepage = "https://linuxmatters.sh/jive/visualiser/";
    license = pkgs.lib.licenses.gpl3Only;
    mainProgram = "jive-visualiser";
    platforms = builtins.attrNames libraries;
  };
}
