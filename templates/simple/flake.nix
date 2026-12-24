{
  inputs.flakelight-treefmt.url = "github:m15a/flakelight-treefmt";

  outputs =
    { flakelight-treefmt, ... }:
    flakelight-treefmt ./. {
      treefmtConfig.programs.nixfmt.enable = true;
    };
}
