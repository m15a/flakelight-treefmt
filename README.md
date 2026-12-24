<!-- vim: set tw=72 spell nowrap: -->

# flakelight-treefmt

This module extends your [flakelight] project to replace the builtin
formatter with one powered by [treefmt-nix].

## Usage

A minimal example looks like this:

```nix
{
  inputs.flakelight-treefmt.url = "github:m15a/flakelight-treefmt";
  outputs =
    { self, flakelight-treefmt, ... }:
    flakelight-treefmt ./. {
      inputs.self = self;
      treefmtConfig = {
        programs.nixfmt.enable = true;
      };
    };
}
```

> [!NOTE]
> You may want to inherit `inputs.self` so that treefmt-nix can locate
> and check the files within your project. If not, it checks files under
> the directory specified by module argument `src`. Read [the flakelight
> documentation][flakelight-src] for more detail.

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
    { self, flakelight-rust, flakelight-treefmt, ... }:
    flakelight-rust ./. {
      inputs.self = self;
      imports = [ flakelight-treefmt.flakelightModules.default ];
      treefmtConfig = { pkgs, ... }: {
        programs.rustfmt.enable = true;
      };
    };
}
```

## Options

### `treefmtConfig`

Your configuration for treefmt-nix. It can be either an inline module
containing `programs.*` etc. (like the example above) or a path to a
configuration file (e.g., `./treefmt.nix`).

If you don't specify the `projectRootFile` option, it defaults to
`flake.nix` (cf. [treefmt-nix configuration docs]).

### `treefmtWrapperInDevShell`

Controls whether the `treefmt` command is added to `devShell.packages`.
The default value is `true`.

### `treefmtProgramsInDevShell`

Controls whether all formatters/linters configured via `treefmtConfig`
(e.g., `nixfmt`) are added to `devShell.packages`.
The default value is `true`.

## License

[The BSD 3-clause license](LICENSE).

[flakelight]: https://github.com/nix-community/flakelight
[flakelight-src]: https://github.com/nix-community/flakelight/blob/master/API_GUIDE.md#module-arguments
[flakelight-rust]: https://github.com/accelbread/flakelight-rust
[treefmt-nix]: https://github.com/numtide/treefmt-nix
[treefmt-nix configuration docs]: https://github.com/numtide/treefmt-nix#configuration
