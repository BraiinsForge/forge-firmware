# Forge Axe firmware

Firmware for the [Braiins Forge Axe](https://braiinsforge.com/products/braiins-forge-axe).
The firmware is built by the `forge-axe-image` and `forge-axe-uf2` packages of
the `forge-micro` submodule; this repository renames their outputs.

## Build

Install Nix with flakes enabled, initialize the submodule, then run:

```sh
./forge-axe/build-firmware
```

This creates:

- `forge-axe/build/forge-axe-master.bin` for firmware updates
- `forge-axe/build/forge-axe-master.uf2` for USB bootloader installation

For a numbered release, pass the positive decimal version used in a
`forge-axe-v<N>` Git tag. N is the commit date of the released `forge-micro`
revision as `YYYYMMDD`, so a release never reports the version `1` that master
builds default to. For example:

```sh
./forge-axe/build-firmware 20261130
```

This embeds firmware version `20261130` and creates `forge-axe-v20261130.bin`
and `forge-axe-v20261130.uf2` in `forge-axe/build/`.
