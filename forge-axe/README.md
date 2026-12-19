# Forge Axe firmware

Firmware for the [Braiins Forge Axe](https://braiinsforge.com/products/braiins-forge-axe).
The firmware is built by the `forge-axe-image` and `forge-axe-uf2` apps of the
`forge-micro` submodule, which stamp the version of this checkout into the
files; this repository renames their outputs.

## Build

Install Nix with flakes enabled, initialize the submodule, then run:

```sh
./forge-axe/build-firmware
```

This creates:

- `forge-axe/build/forge-axe-master.bin` for firmware updates
- `forge-axe/build/forge-axe-master.uf2` for USB bootloader installation

The firmware reports the last annotated tag of this repository followed by the
build time and the commit, such as `2026.12.261219102030.fbdd0cb`, or
`999.99.…` before the first tag.

## Release

A release is an annotated tag of the form `YYYY.MM`, with an optional fix
`.N` and release candidate `.rc.N`, such as `2026.12`, `2026.12.1` or
`2026.12.rc.1`. forge-micro ignores lightweight tags. Pushing the tag builds
and publishes the release:

```sh
git tag -a 2026.12 -m "Forge Axe firmware 2026.12"
git push origin 2026.12
```

To build a release locally, check out the tag in a clean tree and pass it:

```sh
./forge-axe/build-firmware 2026.12
```

This creates `forge-axe-2026.12.bin` and `forge-axe-2026.12.uf2` in
`forge-axe/build/`, and fails unless the firmware reports `2026.12`.
