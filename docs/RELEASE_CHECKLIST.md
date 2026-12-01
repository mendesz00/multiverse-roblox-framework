# Release gates

- [x] Independent implementation and public repository
- [x] MIT license for this repository only
- [x] Standalone test scripts and Studio smoke demo authored
- [x] Wally manifest prepared with publish disabled
- [ ] Observe successful execution of all five runtime scripts on the latest commit
- [ ] Build the latest demo and standalone package, publish CI artifacts, and play the demo in Roblox Studio
- [ ] Review multiplayer integration and adversarial server inputs
- [ ] Verify Wally package layout with wally package --list
- [ ] Authenticate maintainer to publish and create a tagged release
- [ ] Collect real external feedback and adoption evidence

No benchmark, release, external contributor or approval claim is implied by authored code. No private game data is included.

Previous validation: [CI run 46767134185](https://github.com/mendesz00/multiverse-roblox-framework/actions/runs/46767134185) passed unit assertions and both Rojo builds on commit `a8c09fd`. Re-run after any subsequent changes; Studio Play remains unverified.

[CI run 46767323600](https://github.com/mendesz00/multiverse-roblox-framework/actions/runs/46767323600) passed all three prior suites and Rojo builds on commit `b901708`. Current changes require another run.

[CI run 46767800734](https://github.com/mendesz00/multiverse-roblox-framework/actions/runs/46767800734) passed the four prior suites, benchmarks and both Rojo builds. See VALIDATION.md.
