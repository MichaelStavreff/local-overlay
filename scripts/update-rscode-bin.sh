#!/usr/bin/env bash
# Update app-editors/rscode-bin to the latest upstream RSCode release.
set -euo pipefail

repo_root=$(git rev-parse --show-toplevel)
cd "$repo_root"

pkgdir=app-editors/rscode-bin
api_url=https://api.github.com/repos/rokartur/rscode/releases/latest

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

asset_name="RSCode-${pv}-linux-x64.deb"
readarray -t asset_info < <(jq -r --arg name "$asset_name" \
	'.assets[] | select(.name == $name) | [.browser_download_url, (.digest // "")] | @tsv' <<<"$release_json")
if (( ${#asset_info[@]} == 0 )) || [[ -z ${asset_info[0]//$'\t'/} ]]; then
	echo "No ${asset_name} asset in release ${tag}" >&2
	exit 1
fi
asset_url=${asset_info[0]%%$'\t'*}
asset_digest=${asset_info[0]#*$'\t'}

current_ebuild=$(ls "$pkgdir"/rscode-bin-*.ebuild | sort -V | tail -n1)
current_pv=$(basename "$current_ebuild" .ebuild)
current_pv=${current_pv#rscode-bin-}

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
deb="${tmpdir}/${asset_name}"

echo "Downloading ${asset_name}..."
curl -fL --retry 3 -o "$deb" "$asset_url"

if [[ $asset_digest == sha256:* ]]; then
	echo "${asset_digest#sha256:}  ${deb}" | sha256sum -c -
fi

manifest_line=$(printf 'DIST rscode-bin-%s-linux-x64.deb %s BLAKE2B %s SHA512 %s' \
	"$pv" "$(stat -c %s "$deb")" "$(b2sum "$deb" | awk '{print $1}')" "$(sha512sum "$deb" | awk '{print $1}')")

new_ebuild="${pkgdir}/rscode-bin-${pv}.ebuild"
git mv "$current_ebuild" "$new_ebuild"
for old in "$pkgdir"/rscode-bin-*.ebuild; do
	[[ $old == "$new_ebuild" ]] && continue
	git rm -q "$old"
done
printf '%s\n' "$manifest_line" >"${pkgdir}/Manifest"

echo "Updated ${new_ebuild} and Manifest"
