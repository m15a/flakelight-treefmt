# flakelight-treefmt

This module extends your [flakelight] project to replace the built-in
formatter with one powered by [treefmt-nix].

## Quick Start

```bash
nix flake init -t github:m15a/flakelight-treefmt
```

## Usage

A minimal example looks like this:

```nix
{
  inputs.flakelight-treefmt.url = "github:m15a/flakelight-treefmt";

  outputs =
    { flakelight-treefmt, ... }:
    flakelight-treefmt ./. {
      treefmtConfig.programs.nixfmt.enable = true;
    };
}
```

You can also use this module with other flakelight modules.
An example with [flakelight-rust] would be:

```nix
{
  inputs = {
    flakelight-rust.url = "github:accelbread/flakelight-rust";
    flakelight-treefmt.url = "github:m15a/flakelight-treefmt";
    flakelight-treefmt.inputs.flakelight.follows = "flakelight-rust/flakelight";
  };

  outputs =
    { flakelight-rust, flakelight-treefmt, ... }:
    flakelight-rust ./. {
      imports = [ flakelight-treefmt.flakelightModules.default ];
      treefmtConfig.programs.rustfmt.enable = true;
    };
}
```

## Options

### `treefmtConfig`

Your configuration for treefmt-nix. It can be either an inline module or a path
to a configuration file. The default value is `{ }`.

If you don't specify the `treefmtConfig.projectRootFile` option, it defaults to
`flake.nix` (see [treefmt-nix configuration docs]).

### `treefmtProgramsInDevShell`

Controls whether all formatters and linters configured via `treefmtConfig`
(e.g., `nixfmt`) and the `treefmt` command are added to `devShell.packages`.
The default value is `false`.

## Notes

### When and Why `inherit inputs;`

Flakelight generates the `checks.${system}.formatting` output to check
formatting in `nix flake check`.
With flakelight-treefmt, `treefmt` inside the output checks files under the
directory given by the first argument of [`mkFlake`][mkFlake] (typically `./.`)
by default.

When the argument refers to somewhere other than the flake root, say `./subdir`,
you may want to inherit `inputs`, so that treefmt-nix can locate and check all
the files within your flake project via `inputs.self` instead of only those in
`./subdir`. An example:

```nix
{
  outputs =
    { flakelight-treefmt, ... }@inputs:
    flakelight-treefmt ./subdir {
      inherit inputs; # contains `self`
      ...
    };
  ...
}
```

## License

[The BSD 3-Clause License](LICENSE).

[flakelight]: https://github.com/nix-community/flakelight
[flakelight-rust]: https://github.com/accelbread/flakelight-rust
[mkFlake]: https://github.com/nix-community/flakelight/blob/master/API_GUIDE.md#mkflake
[treefmt-nix]: https://github.com/numtide/treefmt-nix
[treefmt-nix configuration docs]: https://github.com/numtide/treefmt-nix#configuration
