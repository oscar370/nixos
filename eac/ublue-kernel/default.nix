# Bazzite's kernel ("ogc" flavor) as Universal Blue builds and signs it,
# unpacked from their akmods container image without rebuilding anything.
# No NVIDIA modules: this machine has an AMD GPU, served by in-tree amdgpu.
# Adapted from https://github.com/hilorioze/nixos-dotfiles (MIT, (c) hilorioze).
{
  fetchurl,
  kmod,
  lib,
  libarchive,
  stdenv,
  # What the kernel is built with; NixOS checks it before enabling what depends on it
  features ? {
    efiBootStub = true;
    ia32Emulation = true;
  },
  ...
}:
let
  sources = lib.importJSON ./sources.json;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "ublue-kernel";
  version = finalAttrs.passthru.modDirVersion;

  srcs = [
    (fetchurl {
      name = "akmods.tar.gz";
      url = "https://ghcr.io/v2/ublue-os/akmods/blobs/sha256:${sources.kernel.layerDigest}";
      sha256 = sources.kernel.layerDigest;
      # ghcr wants a token even for public images, but accepts any
      curlOptsList = [
        "--header"
        "Authorization: Bearer QQ=="
      ];
    })
  ];

  sourceRoot = ".";

  nativeBuildInputs = [
    kmod
    libarchive
  ];

  installPhase = ''
    runHook preInstall

    release=${finalAttrs.passthru.modDirVersion}
    modules=lib/modules/$release

    bsdtar --extract --file kernel-rpms/kernel-core-$release.rpm
    bsdtar --extract --file kernel-rpms/kernel-modules-$release.rpm

    install -D --mode=644 $modules/vmlinuz $out/${finalAttrs.passthru.target}
    install -D --mode=644 $modules/config $out/config

    mkdir --parents $out/$modules
    cp --recursive $modules/kernel $modules/modules.{order,builtin,builtin.modinfo} $out/$modules

    # depmod doesn't match paths with `..` (the amdgpu display tests), and
    # NixOS then takes those modules for external ones
    sed --in-place --regexp-extended ':a; s|[^/]+/\.\./||; ta' $out/$modules/modules.order

    # NixOS merges the modules' certificates; the vendor signed these without any
    touch $out/$modules/modules.cer

    # NixOS' module aggregator only runs depmod when more than one package
    # provides modules (here there's no NVIDIA one), so build the index here;
    # without it modprobe finds nothing, neither for the initrd nor at runtime
    depmod --basedir $out $release

    runHook postInstall
  '';

  # Keep the signed kernel and modules intact
  dontStrip = true;
  dontPatchELF = true;

  passthru = {
    inherit features stdenv;

    modDirVersion = sources.kernel.version;
    target = "bzImage";
    buildDTBs = false;

    kernelAtLeast = lib.versionAtLeast sources.kernel.version;
    kernelOlder = lib.versionOlder sources.kernel.version;

    configfile = "${finalAttrs.finalPackage}/config";

    # The systemd initrd includes kmod only for kernels with modules
    config = {
      isSet = option: option == "MODULES";
      isYes = option: option == "MODULES";
    };
  };

  meta = {
    description = "Kernel and modules signed by Universal Blue";
    homepage = "https://github.com/ublue-os/akmods";
    license = lib.licenses.gpl2Only;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
  };
})
