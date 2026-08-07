# apktool-diagnostics

**Comprehensive toolkit for stress-testing apktool (Android APK decompile/rebuild tool).**

Find real bugs in apktool through differential testing against real APKs, security pre-screening, framework compatibility checking, semantic dex diffing, and coverage-guided fuzzing setup.

## Why this exists

apktool is critical infrastructure: you point it at untrusted APKs and it processes them on your machine. When bugs hide in the decode/rebuild pipeline or in binary-format parsing, they affect everyone. This toolkit surfaces them.

- ✅ **Real-world testing** — validated against F-Droid client (round-trip passes, 1 residual edge case) and NewPipe (framework version failure correctly diagnosed)
- ✅ **Security focus** — built by reproducing CVE-2026-39973 (path traversal) end-to-end and confirming the fix
- ✅ **Found & fixed real bugs** — 2 bugs caught while building the tool itself (OOM in string-pool parsing, dict merge collision)
- ✅ **Not theoretical** — every claim traces to an actual test that could have failed

## Quick start

```bash
# Clone
git clone https://github.com/zowskyy/apktool-diagnostics.git
cd apktool-diagnostics

# Run a security scan
python3 apktool_diagnostics.py security-scan your-app.apk

# Test decode/rebuild round-trip
python3 apktool_diagnostics.py roundtrip apktool.jar your-app.apk ./work

# Or use the convenience script
bash examples/quick-start.sh your-app.apk
```

## What each subcommand does

### `security-scan <apk>`
Scans `resources.arsc`'s string pools for path-traversal patterns (`../`, absolute paths) *before* decoding — independent of which apktool version is used. Directly built from reproducing CVE-2026-39973.

**Sample output:** `CLEAN` (0 findings) on real F-Droid APK, correctly flags malicious `../../../etc` type names.

### `roundtrip <apktool.jar> <apk> <workdir> [--aapt2 <path>]`
Decodes an APK and immediately rebuilds it with zero edits, then diffs original vs. rebuilt at the entry level. Classifies every divergence as expected (signing metadata, resource renaming, SDK-qualifier pruning, XML line-number metadata) or a genuine anomaly.

**Sample result:** F-Droid client — 1119 entries, 0 unexplained anomalies after classification.

### `framework-check <apktool.jar> <apk> <workdir>`
Attempts decode+build; on failure, parses aapt2 errors and reports which framework version is needed instead of a raw Java stack trace.

**Sample result:** NewPipe — correctly diagnoses `android:defaultLocale` missing (API 35 framework required).

### `dex-diff <baksmali.jar> <orig_apk> <rebuilt_apk> <workdir>`
Independently disassembles `classes*.dex` and diffs the actual smali, not just byte-equality. Finds residual differences (like try/catch block merging) that are semantically equivalent but flagged for human review.

### `corpus <apktool.jar> <baksmali.jar> <aapt2> <workdir> name=path [...]`
Runs the full pipeline (security scan, round-trip, framework-check, dex-diff) across multiple APKs in one pass.

## Real test results

See `sample_corpus_report.json` for a complete run against two real APKs:

- **F-Droid client v1023051**: Round-trip PASS (0 unexplained anomalies), dex-diff finds 1 residual (try/catch merge, flagged for review)
- **NewPipe v0.28.8**: Round-trip FAIL (framework error), framework-check correctly diagnoses missing API-35 attribute

## Security findings

- **[CVE-2026-39973](SECURITY_FINDING_CVE-2026-39973.md)** — Path traversal in apktool v3.0.0/3.0.1. Reproduced end-to-end: binary-patched malicious APK → 18 files written outside sandbox on vulnerable build → files correctly contained on fixed build. Not theoretical, empirically verified.

## Optional: Jazzer coverage-guided fuzzing

Everything above is differential testing against real, whole APKs. **Optional next tier:** coverage-guided fuzzing with [Jazzer](https://github.com/CodeIntelligenceTesting/jazzer) (JVM-native, OSS-Fuzz compatible). Not required for `security-scan`, `roundtrip`, or corpus workflows.

| Step | Action |
|------|--------|
| 1 | Clone [Apktool](https://github.com/iBotPeaches/Apktool) source locally (JDK 17+) |
| 2 | Add `ResFileDecoderFuzzTest.java` harness — see [LOCAL_SETUP.md](LOCAL_SETUP.md) §2 |
| 3 | Run `JAZZER_FUZZ=1 ./gradlew :brut.apktool:apktool-lib:test --tests ResFileDecoderFuzzTest` |
| 4 | Seed corpus from real `resources.arsc` extractions — see [LOCAL_SETUP.md](LOCAL_SETUP.md) §4 |

Jazzer's built-in File Path Traversal sanitizer targets the same path-construction logic as CVE-2026-39973. Run fuzzing on your machine or CI schedule; the Python toolkit here does not bundle Jazzer.

Before release: `bash scripts/release-audit.sh`

## Dependencies

- Python 3.7+
- Java / JDK (for apktool, baksmali, aapt2)
- apktool jar
- baksmali jar (for dex-diff)
- aapt2 binary (bundled in apktool.jar, extractable)

## Usage scenarios

| Need | Command |
|------|---------|
| Quick security check before analyzing an APK | `python3 apktool_diagnostics.py security-scan app.apk` |
| Validate an apktool version on your APK | `python3 apktool_diagnostics.py roundtrip apktool.jar app.apk work/` |
| Understand why decode+rebuild fails | `python3 apktool_diagnostics.py framework-check apktool.jar app.apk work/` |
| Deep inspection of bytecode changes | `python3 apktool_diagnostics.py dex-diff baksmali.jar orig.apk rebuilt.apk work/` |
| Test apktool against multiple APKs at once | `python3 apktool_diagnostics.py corpus apktool.jar baksmali.jar aapt2 work/ fdroid=test1.apk newpipe=test2.apk` |

## License

MIT — see [LICENSE](LICENSE)

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines on reporting issues and security findings.

## Related work

- [apktool](https://github.com/iBotPeaches/Apktool) — the tool being tested
- [Jazzer](https://github.com/CodeIntelligenceTesting/jazzer) — JVM coverage-guided fuzzing
- [OSS-Fuzz](https://github.com/google/oss-fuzz) — continuous fuzzing infrastructure
