# Maintaining the portable kernel

Ordinary builds use the committed files in `sources/`. To change them,
edit the feature files in this directory and regenerate the sources.

The `pristine/` submodule pins [Mark Tarver’s original sources](https://github.com/Shen-Language/original-shen-sources).
[compose.shen](../compose.shen) selects the inputs from `pristine/Sources/`.
[manifest.shen](manifest.shen) lists the features in application order.

## Getting started

[Install shen-compose](https://github.com/tizoc/shen-compose/blob/main/README.md#install)
and run these commands from the repository root.

```sh
git submodule update --init -- pristine
make list-modifications
```

Make looks for a sibling shen-compose build first, then searches `PATH`.
Use `make list-modifications Compose=/path/to/shen-compose` to select a binary.
The [CI workflow](../.github/workflows/compatibility-and-tests.yml) pins the
tested release and checksum.

## Changing a feature

Group related changes in one file, even when they affect several kernel
files. Explain why each change is needed. For a new feature, add its name
to the manifest. See [programmable-patterns.shen](programmable-patterns.shen)
for an example and the [directive reference](https://github.com/tizoc/shen-compose/blob/main/DIRECTIVES.md)
for syntax.

Use `make preview-sources OUTPUT=../composed` to preview changes in a new
directory or `make verify-sources` to check the committed output without
writing files. The regression tests require Python 3.

```sh
make update-sources
make test-composition
git diff -- modifications/ sources/
```

Review the diff and commit the feature and generated sources together.
Regeneration requires a clean `sources/` directory. When upgrading upstream,
check out the release tag in `pristine/`, stage it with `git add pristine`
and update the input list in `compose.shen` if the file inventory changed.
