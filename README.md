# Game Claim

Unofficial iPhone Safari port of [spin311's Free Game Claimer](https://github.com/spin311/epic-free-games-claim), GPL-3.0. The immutable upstream commit and reviewed Safari patch are tracked here. The build pulls that exact source, applies the patch, runs the checks and packages the containing iOS app and its Safari extension on GitHub's macOS runner.

## Install the preview
Download GameClaim-unsigned.ipa from a successful **Build Game Claim for iPhone** Actions run. Sign the containing app and provision its embedded Safari extension with a compatible signing method, then install. Enable Game Claim at Settings → Apps → Safari → Extensions and grant access to the Epic storefront. Sign in to Epic normally. Start in list-only mode, and try one confirmed free game.

The preview starts with Epic alone, list-only mode on, and scheduled checks off. This does not bypass authentication, CAPTCHAs, or checkout checks. Scheduled checks while Safari is suspended or the phone is locked are not reliable. Third-party store compatibility and a live claim on an iPhone remain unverified.

## Build
Run the manual GitHub Actions workflow. Build artifacts are attached to the public workflow run for 14 days. The build does not use signing credentials. The job uses the pinned SHA in UPSTREAM-COMMIT.txt plus safari-port.patch. For a local macOS build, use the same source preparation and use bash package-ios.sh with the built resources copied to extension/.
