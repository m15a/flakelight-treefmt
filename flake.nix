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
      checks =
        { lib, pkgs, ... }:
        let
          inherit (lib) hasInfix;
          hasUnsafeInfix = path: text: hasInfix (lib.unsafeDiscardStringContext path) text;
          inherit (pkgs) system;
          eval = f: f.formatter.${system}.drvPath != null && f.checks.${system}.formatting.drvPath != null;
          check =
            test: root:
            assert (f: eval f && test f) (self.lib.mkFlake ./test-src root);
            "";
          checkEval = check (_: true);
        in
        {
          eval = checkEval { };
          project-root-by-default = check (
            f: hasUnsafeInfix "${./test-src}" f.checks.${system}.formatting.buildCommand
          ) { };
          project-root-when-inherit-self = check (
            f: hasUnsafeInfix self.outPath f.checks.${system}.formatting.buildCommand
          ) { inputs.self = self; };
          project-root-file-by-default = check (
            f: hasInfix "--tree-root-file=flake.nix" f.formatter.${system}.text
          ) { };
          project-root-file-custom = check (
            f: hasInfix "--tree-root-file=custom" f.formatter.${system}.text
          ) { treefmtConfig.projectRootFile = "custom"; };
        };
    };

  nixConfig.commit-lock-file-summary = "chore: update flake inputs";
}
