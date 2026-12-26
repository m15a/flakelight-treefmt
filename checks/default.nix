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
  inherit (pkgs.stdenv.hostPlatform) system;
  eval = f: f.formatter.${system}.drvPath != null && f.checks.${system}.formatting.drvPath != null;
  check = name: test: root: {
    inherit name;
    value =
      assert lib.assertMsg ((f: eval f && test f) (self.lib.mkFlake ./src root)) "Test failed: ${name}";
      "";
  };
  checkEval = name: check name (_: true);
in

builtins.listToAttrs [
  (checkEval "eval" { })

  (check "project-root-by-default" (
    f: hasUnsafeInfix "${./src}" f.checks.${system}.formatting.buildCommand
  ) { })

  (check "project-root-when-inherit-self" (
    f: hasUnsafeInfix self.outPath f.checks.${system}.formatting.buildCommand
  ) { inputs.self = self; })

  (check "project-root-file-by-default" (
    f: hasInfix "--tree-root-file=flake.nix" f.formatter.${system}.text
  ) { })

  (check "project-root-file-custom" (
    f: hasInfix "--tree-root-file=custom" f.formatter.${system}.text
  ) { treefmtConfig.projectRootFile = "custom"; })

  (check "no-dev-shell-by-default" (f: !(f ? devShells.${system}.default)) {
    treefmtConfig.programs.nixfmt.enable = true;
  })

  (check "programs-in-dev-shell-by-option"
    (
      f:
      (f ? devShells.${system}.default)
      && builtins.elem pkgs.nixfmt f.devShells.${system}.default.nativeBuildInputs
      && builtins.elem f.formatter.${system} f.devShells.${system}.default.nativeBuildInputs
    )
    {
      treefmtProgramsInDevShell = true;
      treefmtConfig.programs.nixfmt.enable = true;
    }
  )
]
