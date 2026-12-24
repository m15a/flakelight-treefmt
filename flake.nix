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
      checks =
        { lib, pkgs, ... }:
        let
          inherit (lib) hasInfix;
          hasUnsafeInfix = path: text: hasInfix (lib.unsafeDiscardStringContext path) text;
          inherit (pkgs) system;
          eval = f: f.formatter.${system}.drvPath != null && f.checks.${system}.formatting.drvPath != null;
          check =
            test: src: root:
            assert (f: eval f && test f) (self src root);
            "";
          checkEval = check (_: true);
        in
        {
          eval-empty = checkEval ./.empty { };
          project-root-by-default = check (
            f: hasUnsafeInfix "${./.empty}" f.checks.${system}.formatting.buildCommand
          ) ./.empty { };
          project-root-when-inherit-self = check (
            f: hasUnsafeInfix self.outPath f.checks.${system}.formatting.buildCommand
          ) ./.empty { inputs.self = self; };
          project-root-file-by-default = check (
            f: hasInfix "--tree-root-file=flake.nix" f.formatter.${system}.text
          ) ./.empty { };
          project-root-file-custom = check (
            f: hasInfix "--tree-root-file=custom" f.formatter.${system}.text
          ) ./.empty { treefmtConfig.projectRootFile = "custom"; };
        };
    };

  nixConfig.commit-lock-file-summary = "chore: update flake inputs";
}
