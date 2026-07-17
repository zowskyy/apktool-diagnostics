# Publishing apktool-diagnostics to GitHub

Everything is ready. Here's how to publish it.

## Step 1: Create the GitHub repository

1. Go to https://github.com/new
2. Repository name: `apktool-diagnostics`
3. Description: "Comprehensive toolkit for stress-testing apktool (Android APK decompile/rebuild). Includes security scanning, round-trip testing, framework compatibility checking, and fuzzing harness setup."
4. Visibility: **Public**
5. Do NOT initialize with README, .gitignore, or license (we already have these)
6. Click "Create repository"

You'll get a URL like: `https://github.com/zowskyy/apktool-diagnostics.git`

## Step 2: Initialize and push the repo

From your computer:

```bash
cd /path/to/apktool-diagnostics-repo
git init
git add .
git commit -m "Initial commit: apktool stress-testing toolkit with security scanning, round-trip testing, and fuzzing setup"
git branch -M main
git remote add origin https://github.com/zowskyy/apktool-diagnostics.git
git push -u origin main
```

## Step 3: Update your dev.to post

In your dev.to draft, replace the link placeholder with the real GitHub URL:

**Before:**
```markdown
Full verification writeup: [zowskyy/apktool-diagnostics — SECURITY_FINDING_CVE-2026-39973.md](https://github.com/zowskyy/apktool-diagnostics/blob/main/SECURITY_FINDING_CVE-2026-39973.md)
```

**After (same URL, now it'll work):**
```markdown
Full verification writeup: [zowskyy/apktool-diagnostics — SECURITY_FINDING_CVE-2026-39973.md](https://github.com/zowskyy/apktool-diagnostics/blob/main/SECURITY_FINDING_CVE-2026-39973.md)
```

Also add an "Update" section to the post to mention the full toolkit:

```markdown
## Update

This investigation spawned a complete toolkit for stress-testing apktool:

- **Security scanning** — pre-decode check for path-traversal patterns (CVE-2026-39973 class)
- **Round-trip validation** — decode+rebuild with zero edits, then structured diff of all divergences
- **Framework compatibility checker** — diagnoses missing API-level attributes before a build fails
- **Semantic dex diffing** — bytecode-level inspection instead of byte-equality noise
- **Coverage-guided fuzzing harness** — Jazzer setup for finding parser regressions in CI

See the [full toolkit](https://github.com/zowskyy/apktool-diagnostics) for details and usage.
```

## Step 4: Publish the dev.to post

1. Change `published: false` to `published: true`
2. Click "Publish"

## What's in the GitHub repo

```
apktool-diagnostics/
├── README.md                          (quick start, overview)
├── SECURITY_FINDING_CVE-2026-39973.md (CVE reproduction writeup)
├── LOCAL_SETUP.md                     (Jazzer fuzzing setup for your machine)
├── apktool_diagnostics.py             (main tool, 454 lines)
├── sample_corpus_report.json          (real test results)
├── examples/
│   └── quick-start.sh                 (convenience script)
├── LICENSE                            (MIT)
├── .gitignore
├── CONTRIBUTING.md                    (issue & security finding guidelines)
```

## Next steps after publishing

1. **Share** the dev.to post on your usual channels
2. **Consider** opening an issue on the apktool repo linking to the findings — maintainers often appreciate external stress-testing validation
3. **Follow up** with a second post later covering the Jazzer fuzzing harness once you've had a chance to run it locally

---

**Note:** Everything is ready to push. The only thing required from your end is the `git push` commands and the dev.to publish button.
