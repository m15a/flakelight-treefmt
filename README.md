<!-- vim: set tw=72 spell nowrap: -->

# flakelight-treefmt

This module extends your [flakelight] project to replace the builtin
formatter with one powered by [treefmt-nix].

## Usage

> [!TIP]
> **Quick start:**
>
> ```bash
> nix flake init -t github:m15a/flakelight-treefmt
> ```

A minimal example looks like this:

```nix
{
  inputs.flakelight-treefmt.url = "github:m15a/flakelight-treefmt";
  outputs =
    { flakelight-treefmt, ... }:
    flakelight-treefmt ./. {
      treefmtConfig = {
        programs.nixfmt.enable = true;
      };
    };
}
```

> [!NOTE]
> `checks.formatting` by default checks files under the directory
> specified by module argument `src` in [`mkFlake`][mkFlake] (i.e.,
> `./.` in the above example).
>
> When `src` refers to other than the flake root, you may want to
> inherit `inputs.self`, so that treefmt-nix can locate and check all
> the files within your flake project instead of only those in the `src`
> directory.
>
> **Example:**
>
> ```nix
> {
>   outputs =
>     { flakelight-treefmt, ... }@inputs:
>     flakelight-treefmt ./subdir {
>       inherit inputs; # contains `self`
>       ...
>     };
>   ...
> }
> ```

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
[flakelight-rust]: https://github.com/accelbread/flakelight-rust
[mkFlake]: https://github.com/nix-community/flakelight/blob/master/API_GUIDE.md#mkflake
[treefmt-nix]: https://github.com/numtide/treefmt-nix
[treefmt-nix configuration docs]: https://github.com/numtide/treefmt-nix#configuration
