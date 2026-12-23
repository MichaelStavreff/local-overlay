#!/usr/bin/env bash
# Update dev-util/zword-bin to the latest upstream Zword release.
set -euo pipefail

repo_root=$(git rev-parse --show-toplevel)
cd "$repo_root"

pkgdir=dev-util/zword-bin
repo=sai2fast/zword
api_url="https://api.github.com/repos/${repo}/releases/latest"

curl_args=(-fsSL -H "Accept: application/vnd.github+json")
if [[ -n ${GITHUB_TOKEN:-} ]]; then
	curl_args+=(-H "Authorization: Bearer ${GITHUB_TOKEN}")
fi

release_json=$(curl "${curl_args[@]}" "$api_url")

tag=$(jq -er '.tag_name' <<<"$release_json")
pv=${tag#v}
if [[ ! $pv =~ ^[0-9]+(\.[0-9]+)*$ ]]; then
	echo "Unexpected release tag: $tag" >&2
	exit 1
fi

asset_name="zword-v${pv}-x86_64-unknown-linux-gnu.tar.gz"
readarray -t asset_info < <(jq -r --arg name "$asset_name" \
	'.assets[] | select(.name == $name) | [.browser_download_url, (.digest // "")] | @tsv' <<<"$release_json")
if (( ${#asset_info[@]} == 0 )) || [[ -z ${asset_info[0]//$'\t'/} ]]; then
	echo "No ${asset_name} asset in release ${tag}" >&2
	exit 1
fi
asset_url=${asset_info[0]%%$'\t'*}
asset_digest=${asset_info[0]#*$'\t'}

current_ebuild=$(ls "$pkgdir"/zword-bin-*.ebuild | sort -V | tail -n1)
current_pv=$(basename "$current_ebuild" .ebuild)
current_pv=${current_pv#zword-bin-}

echo "Upstream latest: ${pv}; overlay current: ${current_pv}"
if [[ $pv == "$current_pv" ]]; then
	echo "Overlay already up to date."
	exit 0
fi
if [[ $(printf '%s\n%s\n' "$pv" "$current_pv" | sort -V | tail -n1) == "$current_pv" ]]; then
	echo "Overlay version ${current_pv} is newer than upstream latest ${pv}; not downgrading." >&2
	exit 0
fi

tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT

engine_archive="${tmpdir}/zword-bin-${pv}-linux-x86_64.tar.gz"
source_archive="${tmpdir}/zword-bin-${pv}-src.tar.gz"

echo "Downloading ${asset_name}..."
curl -fL --retry 3 -o "$engine_archive" "$asset_url"
if [[ $asset_digest == sha256:* ]]; then
	echo "${asset_digest#sha256:}  ${engine_archive}" | sha256sum -c -
fi

echo "Downloading source archive for v${pv}..."
source_url="https://github.com/${repo}/archive/refs/tags/v${pv}.tar.gz"
curl -fL --retry 3 -o "$source_archive" "$source_url"

# The GUI crate is a separate Cargo workspace whose lockfile lives inside the
# source archive. Generate the CRATES list and download every locked crate so
# the Manifest covers the optional gui USE flag as well.
crates_file="${tmpdir}/crates.txt"
python3 - "$source_archive" "$pv" >"$crates_file" <<'PY'
import sys
import tarfile
import tomllib

archive, pv = sys.argv[1], sys.argv[2]
with tarfile.open(archive, "r:gz") as tf:
    try:
        member = tf.extractfile(f"zword-{pv}/gui/Cargo.lock")
    except KeyError:
        member = None
    if member is None:
        raise SystemExit(f"gui/Cargo.lock missing from source archive {archive}")
    lock = tomllib.load(member)

crates = set()
for pkg in lock.get("package", []):
    source = pkg.get("source")
    if source is None:
        continue
    if not source.startswith("registry+https://github.com/rust-lang/crates.io-index"):
        raise SystemExit(f"unsupported non-crates.io source for {pkg['name']}: {source}")
    crates.add(f"{pkg['name']}@{pkg['version']}")
if not crates:
    raise SystemExit("no registry crates in gui/Cargo.lock")

print("\n".join(sorted(crates)))
PY

crate_dir="${tmpdir}/crates"
mkdir -p "$crate_dir"
python3 - "$crates_file" >"${tmpdir}/crate-urls.txt" <<'PY'
import sys

for line in open(sys.argv[1], encoding="utf-8"):
    name, version = line.strip().split("@", 1)
    print(f"https://static.crates.io/crates/{name}/{name}-{version}.crate")
PY
echo "Downloading $(wc -l <"$crates_file") crates..."
(cd "$crate_dir" && xargs -P 8 -n 1 -r curl -fsSL --retry 3 -O <"${tmpdir}/crate-urls.txt")
downloaded=$(find "$crate_dir" -maxdepth 1 -name '*.crate' | wc -l)
expected=$(wc -l <"$crates_file")
if (( downloaded != expected )); then
	echo "Downloaded ${downloaded} crates, expected ${expected}" >&2
	exit 1
fi

manifest="${tmpdir}/Manifest"
: >"$manifest"

for item in \
	"zword-bin-${pv}-linux-x86_64.tar.gz:${engine_archive}" \
	"zword-bin-${pv}-src.tar.gz:${source_archive}"; do
	dist=${item%%:*}
	file=${item#*:}
	printf 'DIST %s %s BLAKE2B %s SHA512 %s\n' \
		"$dist" "$(stat -c %s "$file")" \
		"$(b2sum "$file" | awk '{print $1}')" \
		"$(sha512sum "$file" | awk '{print $1}')" >>"$manifest"
done

(
	cd "$crate_dir"
	for crate in *.crate; do
		printf 'DIST %s %s BLAKE2B %s SHA512 %s\n' \
			"$crate" "$(stat -c %s "$crate")" \
			"$(b2sum "$crate" | awk '{print $1}')" \
			"$(sha512sum "$crate" | awk '{print $1}')"
	done
) >>"$manifest"
LC_ALL=C sort -k2 "$manifest" -o "$manifest"

new_ebuild="${pkgdir}/zword-bin-${pv}.ebuild"
git mv "$current_ebuild" "$new_ebuild"
for old in "$pkgdir"/zword-bin-*.ebuild; do
	[[ $old == "$new_ebuild" ]] && continue
	git rm -q "$old"
done

python3 - "$new_ebuild" "$crates_file" <<'PY'
import re
import sys

path, crates_path = sys.argv[1], sys.argv[2]
text = open(path, encoding="utf-8").read()
crates = open(crates_path, encoding="utf-8").read().splitlines()
block = 'CRATES="\n' + "".join(f"\t{line}\n" for line in crates) + '"\n'
pattern = re.compile(r'^CRATES="\n.*?^"\n', re.MULTILINE | re.DOTALL)
updated, count = pattern.subn(lambda _match: block, text, count=1)
if count != 1:
    raise SystemExit(f"CRATES block not found in {path}")
with open(path, "w", encoding="utf-8") as f:
    f.write(updated)
PY

cp "$manifest" "${pkgdir}/Manifest"

echo "Updated ${new_ebuild} and Manifest"
