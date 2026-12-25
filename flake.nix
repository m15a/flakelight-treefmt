# flakelight-treefmt -- A flakelight module for treefmt-nix integration.
# Copyright (c) 2025, NACAMURA Mitsuhiro <m15@m15a.dev>
# SPDX-License-Identifier: BSD-3-Clause
{
  description = "A flakelight module for treefmt-nix integration.";

  inputs = {
    flakelight.url = "github:nix-community/flakelight";
    treefmt-nix.url = "github:numtide/treefmt-nix";
    treefmt-nix.inputs.nixpkgs.follows = "flakelight/nixpkgs";
  };

  outputs =
    {
      self,
      flakelight,
      treefmt-nix,
      ...
    }@inputs:
    flakelight ./. {
      inherit inputs;
      imports = [
        flakelight.flakelightModules.extendFlakelight
        ./flakelight-treefmt.nix
      ];
      flakelightModule =
        { lib, ... }:
        {
          imports = [ ./flakelight-treefmt.nix ];
          inputs.treefmt-nix = lib.mkDefault treefmt-nix;
        };
      treefmtConfig.programs = {
        nixfmt.enable = true;
        rumdl-format.enable = true;
      };
      templates = rec {
        default = simple;
        simple = {
          path = ./templates/simple;
          description = "Simple example of flakelight-treefmt";
        };
      };
      checks = { lib, pkgs, ... }: import ./checks { inherit self lib pkgs; };
    };

  nixConfig.commit-lock-file-summary = "chore: update flake inputs";
}
