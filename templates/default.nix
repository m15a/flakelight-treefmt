# flakelight-treefmt -- A flakelight module for treefmt-nix integration.
# Copyright (c) 2025, NACAMURA Mitsuhiro <m15@m15a.dev>
# SPDX-License-Identifier: BSD-3-Clause

rec {
  default = simple;
  simple = {
    path = ./simple;
    description = "Simple example of flakelight-treefmt.";
  };
}
