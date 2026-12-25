# flakelight-treefmt -- A flakelight module for treefmt-nix integration.
# Copyright (c) 2025, NACAMURA Mitsuhiro <m15@m15a.dev>
# SPDX-License-Identifier: BSD-3-Clause
{
  self,
  lib,
  pkgs,
}:

let
  inherit (lib) hasInfix;
  hasUnsafeInfix = path: text: hasInfix (lib.unsafeDiscardStringContext path) text;
  inherit (pkgs) system;
  eval = f: f.formatter.${system}.drvPath != null && f.checks.${system}.formatting.drvPath != null;
  check =
    test: root:
    assert (f: eval f && test f) (self.lib.mkFlake ./src root);
    "";
  checkEval = check (_: true);
in

{
  eval = checkEval { };

  project-root-by-default = check (
    f: hasUnsafeInfix "${./src}" f.checks.${system}.formatting.buildCommand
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
}
