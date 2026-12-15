# Releasing a new RealTube version

1. Get the official SmartTube APKs for the version (arm64-v8a and armeabi-v7a) and check they are signed by SmartTube's key:
   `keytool -printcert -jarfile <apk>`, SHA-256 `10:97:35:AA:24:FE:85:E2:E1:62:3E:BB:3B:1E:CC:4B:F4:26:3F:4C:63:74:E4:41:1D:64:6B:FA:2E:DA:48:2A`.
2. If SmartTube's version changed, refresh `patches/` against it (the diffs must apply cleanly).
3. Set the new version in `patches/apktool.yml.diff`. Version code rule: SmartTube's version code × 10 + RealTube build number (32.97 + build 1 = 24871). It must always go up.
4. Build both: `KS_PASS=… APKTOOL=apktool.jar SIGNER=uber-apk-signer.jar ./build.sh <smarttube.apk> <keystore.jks> <alias>`.
   Always sign with the same RealTube key, or updates won't install over existing copies.
5. Put both APKs in `download/` named `RealTube_<version>_<abi>.apk`, update `download/SHA256SUMS.txt`.
6. In `update/realtube.json`, point the download links at the new files and add an entry for the new version with its `versionCode` and changelog.
7. Commit and push. Installed copies offer the update the next time they check.
