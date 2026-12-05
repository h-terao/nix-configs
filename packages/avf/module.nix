args@{
  config,
  inputs,
  lib,
  # Include pkgs in the arguments forwarded to the upstream modules.
  pkgs,
  ...
}:
let
  scriptedInitrdTogglePath = [
    "boot"
    "initrd"
    "systemd"
    "enable"
  ];

  withoutScriptedInitrdToggle =
    upstreamConfig:
    if lib.hasAttrByPath scriptedInitrdTogglePath upstreamConfig then
      lib.updateManyAttrsByPath [
        {
          path = lib.init scriptedInitrdTogglePath;
          update = systemd: builtins.removeAttrs systemd [ (lib.last scriptedInitrdTogglePath) ];
        }
      ] upstreamConfig
    else
      upstreamConfig;

  # Upstream has no enable option. Gate its config and imported profiles
  # (including qemu-guest), while keeping option declarations unconditional.
  withAvfEnable =
    module:
    let
      upstream = (if lib.isFunction module then module else import module) args;
    in
    {
      imports = map withAvfEnable (upstream.imports or [ ]);
      options = upstream.options or { };
      config = lib.mkIf config.avf.enable (
        withoutScriptedInitrdToggle (upstream.config or (builtins.removeAttrs upstream [ "imports" ]))
      );
    };
in
{
  imports = [ (withAvfEnable inputs.nixos-avf.nixosModules.avf) ];

  options = {
    avf.enable = lib.mkEnableOption "Android Virtualization Framework support";

    # Preserve upstream's conditions and settings, and any other kernel patches.
    boot.kernelPatches = lib.mkOption {
      apply = map (
        patch:
        if config.avf.enable && (patch.name or "") == "avf-ballon" then
          patch
          // {
            patch = pkgs.callPackage ./. { originalPatch = patch.patch; };
          }
        else
          patch
      );
    };
  };
}
