# Maintainer release procedure

1. Check GitHub Actions for successful tests and builds. Record links, not guesses.
2. Open the demo in a separate Roblox Studio place and run Play. Test actual multiplayer integration separately.
3. Run `wally package --list` with the approved Wally version and inspect the package contents.
4. After review, remove `private = true` from wally.toml, authenticate locally with Wally, and publish only if package ownership and licensing are confirmed. Never put an auth token into source control.
5. Create a prerelease on GitHub from the validated commit. Use a stable release only after further validation.
6. Invite developers to try the examples and report genuine issues.

GitHub commits may expose the author email. Review GitHub's email privacy options and use a GitHub-provided no-reply address for future commits if appropriate.
