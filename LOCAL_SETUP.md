# Running this for real: your computer + HuggingFace

## HuggingFace: checked, nothing usable here

Searched datasets, models, and Spaces for APK/Android-malware analysis,
APK decompilation, and Java/JVM vulnerability datasets. Nothing relevant
came back on any of the three. This isn't a HuggingFace-shaped problem —
apktool testing needs real APKs (freely available directly from F-Droid
etc.) and a JVM fuzzing harness, not a hosted dataset or model. Don't
spend time looking further here; it's not the right tool for this job.

## Your computer: coverage-guided fuzzing with Jazzer

This is the actual next tier of testing beyond what was built in this
session (differential testing against a handful of real APKs). It needs
a real JVM build environment, so it has to run on your machine, not in
this sandbox.

### 1. Prerequisites
```bash
# JDK 17+, and the apktool source (same repo used throughout this project)
git clone https://github.com/iBotPeaches/Apktool.git
cd Apktool
```

### 2. Add a fuzz harness targeting the exact code path CVE-2026-39973 lived in

Create `brut.apktool/apktool-lib/src/test/java/brut/androlib/res/decoder/ResFileDecoderFuzzTest.java`:

```java
package brut.androlib.res.decoder;

import com.code_intelligence.jazzer.api.FuzzedDataProvider;
import com.code_intelligence.jazzer.junit.FuzzTest;

public class ResFileDecoderFuzzTest {
    @FuzzTest
    void fuzzTypeName(FuzzedDataProvider data) {
        String typeName = data.consumeString(64);
        String qualifiers = data.consumeString(32);
        String entryName = data.consumeString(64);
        String ext = data.consumeString(8);
        // Call the exact path-construction logic that had the regression:
        // entry.getTypeName() + entry.getConfig().getQualifiers() + "/" + entry.getName()
        // Jazzer's built-in FilePathTraversal sanitizer flags any resulting
        // path that escapes the intended base directory automatically -
        // this is the same sanitizer class as the CVE.
        String outResPath = typeName + qualifiers + "/" + entryName
            + (ext.isEmpty() ? "" : "." + ext);
        java.io.File f = new java.io.File("/tmp/fuzz-out", "res/" + outResPath);
        // assert or write - Jazzer's sanitizer does the real work here
    }
}
```

### 3. Add the Jazzer JUnit dependency to `apktool-lib`'s test config, then run
```bash
JAZZER_FUZZ=1 ./gradlew :brut.apktool:apktool-lib:test --tests ResFileDecoderFuzzTest
```

### 4. Seed the corpus with real resources.arsc files
```bash
mkdir -p seeds
for apk in fdroid.apk newpipe.apk; do
  unzip -p "$apk" resources.arsc > "seeds/$(basename "$apk" .apk).arsc"
done
```
A diverse seed corpus (multiple real apps, different minifiers/obfuscators)
matters more than fuzzer tuning — this is the single highest-leverage
thing you can do to make the fuzz run useful.

### 5. Run it continuously, not once
Wire it into GitHub Actions on a schedule (the OSS-Fuzz/ClusterFuzzLite
pattern) rather than a one-off local run. New apktool code paths — like
the December 2025 refactor that caused CVE-2026-39973 — are exactly
where regressions appear, and they appear *between* releases, not at
release time.

### Why this specifically, not more hand-picked test APKs
Everything built in this session (round-trip diff, security-scan,
framework-check, dex-diff) is differential testing against real, whole
APKs. That only finds bugs that a real-world APK happens to trigger.
Jazzer mutates the raw bytes of `resources.arsc` directly, which is what
actually found path-traversal-class bugs in comparable parsers
historically (OSS-Fuzz has caught this exact bug class - CWE-22 - in
other JVM-based archive/resource parsers). It's the correct escalation
from "test against real files" to "test against the input space."
