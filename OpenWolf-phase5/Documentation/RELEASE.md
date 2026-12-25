# Release checklist
## Test by hand
- [ ] Each app opens, does its main task and quits
- [ ] Light and dark mode; external display; sleep and wake
- [ ] Deny each permission and check the app does not crash
- [ ] Activity Monitor: note idle CPU and memory per app
## Publish
1. Add a LICENSE file.
2. `./Scripts/release.sh 0.5.0`
3. On GitHub, create a release tagged v0.5.0 and attach both files from dist/.
4. Set REPO in Website/app/content.ts.
## Notarizing (needs a paid Apple Developer account)
Install a "Developer ID Application" certificate, run `xcrun notarytool store-credentials openwolf`, then:
`SIGN_ID="Developer ID Application: NAME (TEAMID)" NOTARY_PROFILE=openwolf ./Scripts/release.sh 0.5.0`
