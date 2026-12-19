#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
script=$repo_root/forge-axe/build-firmware
tmp=$(mktemp -d /tmp/claude-1001/forge-firmware-test.XXXXXX)
build_dir=$repo_root/forge-axe/build
# forge-micro's apps write into build/ at the root of the checkout.
app_dir=$repo_root/build

[[ -e $build_dir ]] && mv -- "$build_dir" "$tmp/forge-axe-build.saved"
[[ -e $app_dir ]] && mv -- "$app_dir" "$tmp/root-build.saved"

cleanup() {
    rm -rf -- "$build_dir" "$app_dir"
    [[ -e $tmp/forge-axe-build.saved ]] && mv -- "$tmp/forge-axe-build.saved" "$build_dir"
    [[ -e $tmp/root-build.saved ]] && mv -- "$tmp/root-build.saved" "$app_dir"
    rm -rf -- "$tmp"
}
trap cleanup EXIT

expect_failure() {
    local expected=$1
    shift
    if output=$("$@" 2>&1); then
        echo "expected failure: $*" >&2
        exit 1
    fi
    grep -Fq -- "$expected" <<<"$output"
}

# Stands in for `nix run` of forge-micro's apps: it writes the file named
# by the version into build/ of the current directory and prints its path
# last. An untagged version holds the time of the build, so unless the
# script fixes one time the two files name two versions.
mkdir -p "$tmp/bin"
cat >"$tmp/bin/nix" <<EOF
#!/usr/bin/env bash
printf '%s\n' "\$*" >>'$tmp/nix-calls'
case \${!#} in
    *#forge-axe-image) extension=bin ;;
    *#forge-axe-uf2) extension=uf2 ;;
    *) exit 64 ;;
esac
version=\${FAKE_VERSION:-2026.12.\${CI_PIPELINE_CREATED_AT:-\$(date +%s%N)}}
if [[ \$extension == uf2 && -n \${FAKE_UF2_VERSION-} ]]; then
    version=\$FAKE_UF2_VERSION
fi
mkdir -p build
file=\$PWD/build/forge-forge-axe-\$version.\$extension
printf '%s %s\n' "\$version" "\$extension" >"\$file"
echo "forge-axe \$extension \$version written to:" >&2
echo "\$file"
EOF
chmod +x "$tmp/bin/nix"
run() {
    (cd /; PATH="$tmp/bin:$PATH" "$script" "$@")
}

expect_failure "usage:" run 2026.12 2026.12.1

# A master build keeps the names that the rolling master release
# replaces, and both of its files report one version.
unset CI_PIPELINE_CREATED_AT
run
read -r bin_version bin_extension <"$build_dir/forge-axe-master.bin"
read -r uf2_version uf2_extension <"$build_dir/forge-axe-master.uf2"
[[ $bin_extension == bin && $uf2_extension == uf2 ]]
[[ $bin_version == "$uf2_version" ]]

# Every app runs at the root of the checkout, whatever the caller's
# directory, with the option rostnix needs.
grep -Fxq "run --option allow-unsafe-native-code-during-evaluation true $repo_root#forge-axe-image" "$tmp/nix-calls"
grep -Fxq "run --option allow-unsafe-native-code-during-evaluation true $repo_root#forge-axe-uf2" "$tmp/nix-calls"

# A release is named by its tag.
FAKE_VERSION=2026.12 run 2026.12
grep -Fxq "2026.12 bin" "$build_dir/forge-axe-2026.12.bin"
grep -Fxq "2026.12 uf2" "$build_dir/forge-axe-2026.12.uf2"

# A lightweight or misplaced tag leaves the build an untagged version,
# which must not be published as the release.
FAKE_VERSION=2026.11.261219102030.fbdd0cb expect_failure "not 2026.12" run 2026.12

# The image and the UF2 of one build must report one version.
FAKE_VERSION=2026.12 FAKE_UF2_VERSION=2026.12.1 expect_failure "two versions" run
