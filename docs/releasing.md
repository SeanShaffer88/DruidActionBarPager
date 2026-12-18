# Canonical package and release workflow

The packager uses Python's standard library. From the repository root:

    python -B tools/package_release.py --tag v1.3.2 --output <outside-addon-directory>
    python -B tools/package_release.py --tag v1.3.2 --check <archive.zip>
    python -B -m unittest discover -s tests -p "test_*.py"

The TOC version must match the explicit tag. Inventory must equal the TOC's Lua files plus declared bindings, metadata and media. Symlinks, unsafe paths and case aliases are refused. Archives contain one DruidActionBarPager directory, sorted entries, stored bytes, fixed timestamps and permissions. Known UTF-8 text uses LF in the package; CRLF checkouts normalize to the same bytes. Binary images are unchanged. The .gitattributes file records the same contract for future checkouts. Verification compares every archive entry with this canonical source representation.

Pull requests run addon and packaging regressions and build the same archive on Linux and Windows. A version-tag push, or manual dispatch naming an existing version tag, verifies the exact tag commit before packaging. Publishing waits for both regression/package verification and byte-identical Windows parity. The release job consumes the verified artifact without re-zipping it, verifies its checksum, and creates the release with both assets together.

An existing release is never clobbered. A rerun downloads its existing assets and matches their checksum manifest and ZIP bytes against the verified artifact. A mismatch fails for explicit investigation. Newly hosted assets receive the same readback comparison. Publication has not been exercised by local mock tests; CI and hosted-asset verification supply that evidence when a future tag is authorized.

Run `python -B tools/package_release.py --tag vX.Y.Z --plan-json` to check the
release version and preview its file list without writing anything. Replace
`vX.Y.Z` with the version in the addon's TOC.

Add `--json` to a package build or to `--check ARCHIVE.zip` to report the result as JSON.


## 1.3.2 verification boundary

This change is a refinement pass: unchanged rebuilds skip the attach and frame scan, extra-bar discovery is cached for half a second per burst, config-panel refreshes are debounced, form classification drops secret-marked values, the first login per character prints one setup line, and guessed button slots are reported instead of silent. No paging behaviour, settings schema (beyond one added per-character intro flag), or SavedVariables layout changes.

Run the Lua checks, the package tests, and canonical archive readback on the versioned candidate. The hosted workflow runs the same checks and compares Linux and Windows archive bytes before publication. This verifies the package and the simulated client path. It does not verify the first-login line in the live client, rapid form changes, live keybind or click behavior, or the separate EllesmereUI report.

## 1.3.1 verification boundary

The change from [PR #17](https://github.com/SeanShaffer88/DruidActionBarPager/pull/17) restores the resolved Dominos action, not the addon's default slot. Two regression checks reproduced the wrong slot on the original code and passed with the fix. The test keeps an empty override button empty and exercises the combat-lockdown guard in the Lua harness.

Run the Lua checks, the package tests, and canonical archive readback on the versioned candidate. The hosted workflow runs the same checks and compares Linux and Windows archive bytes before publication. This verifies the package and the simulated client path. It does not verify rapid form changes, live keybind or click behavior, or the separate EllesmereUI report. See [the compatibility notes](compatibility.md#dominos-native-page-handoff).
