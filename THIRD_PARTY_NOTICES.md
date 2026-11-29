# Node-Stable third-party source and license notices

The Node-Stable distribution combines code from multiple upstream projects. **Independent maintenance does not imply ownership of upstream copyrights.** This file is attribution and source-availability information, not a legal opinion or a claim that the whole combined binary has one single license.

## Direct modified/embedded dependencies

| Source | Build relationship | License evidence | Source availability |
| --- | --- | --- | --- |
| Modified sing-box (SagerNet; fork by cedar2025) | `github.com/sagernet/sing-box` replaced with owner-preserved copy, original pinned SHA `2e665cb7e295949ba7c5536f9b7754f94ab78cee` | `third_party/sing-box/LICENSE` in the corresponding source archive identifies GPL-3.0-or-later and has an additional name/association clause | Vendored source snapshot in `third_party/sing-box` of this repository; preserve the upstream commit identification and applicable license notices in the corresponding source distribution |
| sing-anytls | Local replace `./third_party/sing-anytls` | `third_party/sing-anytls/LICENSE` GPL-3.0-or-later | In the corresponding source archive and Node-Stable source tree |
| sing-quic | Local replace `./third_party/sing-quic` | `third_party/sing-quic/LICENSE` GPL-3.0-or-later | In the corresponding source archive and Node-Stable source tree |
| Xray-core | Local replace `./third_party/xray-core` | `third_party/xray-core/LICENSE` Mozilla Public License 2.0 | In the corresponding source archive and Node-Stable source tree |

Upstream copyright holders retain their respective rights. Preserve all original copyright, license and special naming notices when redistributing these sources or modifications.

The full GNU GPL version 3 text is preserved at `licenses/GPL-3.0.txt` and shipped as `THIRD-PARTY-GPL-3.0-LICENSE` with the binaries. This complements, rather than replaces, component-specific notices and additional applicable terms.

## Source and build instructions

Each v1.0.5 approved distribution is intended to include:

- `node-stable-v105-corresponding-source.tar.gz`, containing the checked-out candidate's tracked project sources, modified sing-box snapshot, other local replacements and their license files.
- `BUILD_FROM_SOURCE.txt`, documenting the target source commit and build commands.
- `SOURCE_COMMIT`, `OWNED_SINGBOX_COMMIT` and `SHA256SUMS`, tying published source and binary assets together.

The source archive does **not** necessarily contain all transitive Go modules, nor does it constitute proof of an entirely offline build. The reviewed module dependency graph, module downloads and other third-party license obligations still need assessment before declaring the release legally complete.

## Open publication issues

1. The project README describes its own license as MPL-2.0, but this repository does not yet contain a root-level license grant or verified per-file licensing basis for all original Node-Stable material. **Do not assume README wording alone assigns GPL or MPL to all bundled code.**
2. The modified sing-box license includes additional terms concerning name/association, which must be preserved and reviewed along with GPL-3.0-or-later before distributing a combined binary.
3. Audit the complete Go dependency graph, matching license texts, source access terms and attribution. Investigate static-linking and compatibility of licenses with the binary distribution before public release.
4. Do not mark the `license_review` release evidence gate PASS without a documented review, supporting links and an explicit approver.

The user's running production node is not upgraded by publication of this source notice.
