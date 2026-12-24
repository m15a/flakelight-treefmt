# flakelight-treefmt -- A flakelight module for treefmt-nix integration.
# Copyright (c) 2025, NACAMURA Mitsuhiro <m15@m15a.dev>
# SPDX-License-Identifier: BSD-3-Clause
{
  lib,
  config,
  inputs,
  src,
  ...
}:

let
  inherit (builtins) attrValues;
  inherit (lib)
    mkDefault
    mkForce
    mkIf
    mkMerge
    mkOption
    ;
  inherit (lib.types)
    bool
    deferredModule
    ;
  inherit (inputs.treefmt-nix.lib) evalModule;

  tfcfg = {
    imports = [ config.treefmtConfig ];
    projectRootFile = mkDefault "flake.nix";
  };
  build = pkgs: (evalModule pkgs tfcfg).config.build;
  wrapper = pkgs: (build pkgs).wrapper;
in

{
  options = {
    treefmtConfig = mkOption {
      description = "Treefmt configuration module.";
      type = deferredModule;
      default = { };
    };

    treefmtWrapperInDevShell = mkOption {
      description = "Whether to add treefmt wrapper to `devShell.packages`.";
      type = bool;
      default = true;
    };

    treefmtProgramsInDevShell = mkOption {
      description = "Whether to add treefmt programs to `devShell.packages`.";
      type = bool;
      default = true;
    };
  };

  config = mkMerge [
    (mkIf config.treefmtWrapperInDevShell {
      devShell.packages = pkgs: [ (wrapper pkgs) ];
    })
    (mkIf config.treefmtProgramsInDevShell {
      devShell.packages = pkgs: attrValues (build pkgs).programs;
    })
    {
      formatter = mkForce wrapper;
      checks.formatting = mkForce (pkgs: (build pkgs).check (if inputs ? self then inputs.self else src));
    }
  ];
}
