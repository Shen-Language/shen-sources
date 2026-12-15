## Important User Notice

This repository contains a partial Shen language implementation, aimed at developers working on Shen itself, **not** a full version ready for general programming use.

> For beginners, it is **highly** recommended that they start first with the [main website](https://shenlanguage.org) and to join [the mailing list](https://groups.google.com/forum/#!forum/qilang).

To write and run Shen programs, please use one of these user-friendly options:

- **Windows Users**: Download pre-compiled [SBCL port binaries](https://shenlanguage.org/download.html).
- **Direct from Source**: Non-Windows users can obtain the [latest sources](https://shenlanguage.org/download.html) and run `(load "install.lsp")` in an SBCL REPL.
- **Shen/Scheme**: Explore [Shen/Scheme](https://github.com/tizoc/shen-scheme), available as binaries or buildable from source.

These resources provide complete Shen environments for programming. 

---

[![Current Release](https://img.shields.io/badge/release-43.8-blue.svg)](https://github.com/Shen-Language/shen-sources/releases)

# Shen Sources

<a href="http://www.shenlanguage.org">
  <img src="https://raw.githubusercontent.com/Shen-Language/shen-sources/master/assets/shen.png" align="right">
</a>

This repository maintains the portable kernel of [Mark Tarver’s](http://www.marktarver.com/) Shen programming language. Ports use the kernel to build a complete Shen implementation.

The [Shen language documentation](http://shenlanguage.org/shendoc.htm) is available on the main website.

## Changing the portable kernel

The files in `sources/` are generated and committed to Git. Ordinary builds and ports use them directly. You only need the `pristine/` submodule and [shen-compose](https://github.com/tizoc/shen-compose) to regenerate or verify the portable sources.

In a Git checkout, `pristine/` pins a release from [the original Shen distributions](https://github.com/Shen-Language/original-shen-sources). The [composition configuration](compose.shen) selects the upstream inputs. Each feature in `modifications/` describes what the portable kernel changes and why.

To contribute a kernel change, follow the [maintainer guide](modifications/README.md) to install shen-compose, then initialize the submodule and inspect the existing changes.

```sh
git submodule update --init -- pristine
make list-modifications
```

Edit the relevant feature in `modifications/`, run `make update-sources` and `make test-composition`, then review the diff. Commit the feature and its regenerated `sources/` files together.

## Generating Kλ

The [kernel release packages](https://github.com/Shen-Language/shen-sources/releases) include prebuilt Kλ.

Shen is a self-hosted language, so its kernel implementation is written in Shen. Building Kλ from the Shen sources requires an executable built from the previous release of Shen.

### Using Pre-Built Shen/Scheme (Recommended)

A prebuilt copy of a reference implementation can be pulled down by running `make fetch`. The executable `shen-scheme` will be dropped under the `shen-scheme/bin` folder. Render the Kλ by running `make klambda` or just `make`.

### Using Another Executable

Using your own executable is the same as above, except you override the `Shen` variable like this: `make klambda Shen="/path/to/shen"`.

## Releases

Release packages containing the pre-built Kλ, Shen sources and build scripts, standard library, test suite, and benchmarks are created using `make release`. Archives appear under the `release/` folder in both `zip` and `tar.gz` format. The included `Makefile` uses the packaged `VERSION` file when Git metadata is not available, so the Kλ can be rebuilt directly from an extracted release.

Packages can be created for any version, but when uploading to the releases page, make sure to have built the specific tagged revision.

```
make pure
git checkout shen-43.8
make fetch
make klambda
make release
```

Building release packages on Windows currently requires the [7-zip](http://www.7-zip.org/) command `7z` to be accessible from the command line.

## Porting Shen

Start with the [porting guide](doc/porting.md). For existing ports, read the
[versioned upgrade guide](doc/port-upgrades.md) for each kernel release and the
[performance guide](doc/port-performance.md) for optional backend improvements.

Refer to `doc/` and [the wiki](https://github.com/Shen-Language/wiki/wiki) for instructions on building a certifiable port of Shen. If you get your port to run the standard test suite successfully, let us know on [the mailing list](https://groups.google.com/forum/#!forum/qilang) and your port will be certified.

Happy Programming!

神
