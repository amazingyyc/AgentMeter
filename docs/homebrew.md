# Homebrew releases

Push a `vMAJOR.MINOR.PATCH` tag to build and publish the Apple Silicon and Intel
archives used by the Homebrew cask. The release workflow signs the app with
Developer ID, submits it to Apple for notarization, staples the ticket, and
checks the result with Gatekeeper before publishing either archive.

Before creating the first release, configure these GitHub Actions repository
secrets:

- `APPLE_CERTIFICATE_BASE64`: base64-encoded Developer ID Application `.p12`
  certificate.
- `APPLE_CERTIFICATE_PASSWORD`: password for that certificate.
- `APPLE_SIGNING_IDENTITY`: exact Developer ID Application identity used by
  `codesign`.
- `APPLE_ID`: Apple Developer account email.
- `APPLE_APP_SPECIFIC_PASSWORD`: app-specific password for that account.
- `APPLE_TEAM_ID`: Apple Developer team identifier.

The cask uses the latest GitHub release URL, so upgrade it explicitly with:

```sh
brew upgrade --cask --greedy amazingyyc/AgentMeter/amazingyyc-agent-meter
```
