# Contributing to apktool-diagnostics

This project tests real APKs against apktool to find bugs and verify fixes.

## Running tests locally

```bash
python3 apktool_diagnostics.py security-scan <apk>
python3 apktool_diagnostics.py roundtrip apktool.jar <apk> <workdir>
python3 apktool_diagnostics.py dex-diff baksmali.jar <orig> <rebuilt> <workdir>
```

## Reporting issues

If you find an APK that triggers unexpected behavior:

1. Run the diagnostics tool and capture the output
2. Report the issue with:
   - The APK's package name and version
   - The apktool version used
   - The exact command that failed
   - The output from apktool_diagnostics

## Security findings

If you discover a security issue:

1. Do **not** open a public GitHub issue
2. Email security details to the project maintainers
3. Allow time for a fix and CVE coordination before public disclosure

Findings should include:
- Reproducible test case or PoC
- Root cause analysis (if possible)
- Proposed fix (optional but appreciated)
