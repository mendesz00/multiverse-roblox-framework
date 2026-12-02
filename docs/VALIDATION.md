# Validation evidence

The authoritative evidence for a specific commit is its GitHub Actions run, not an unchecked claim in a README.

- [Run 46767323600](https://github.com/mendesz00/multiverse-roblox-framework/actions/runs/46767323600): three test scripts and two Rojo builds passed on b901708.
- [Run 46767800734](https://github.com/mendesz00/multiverse-roblox-framework/actions/runs/46767800734): four test scripts, benchmarks and two Rojo builds passed on 5c553d7.
- On the second run, 100,000 queue push/drain iterations took 0.020201 seconds; 10,000 spatial queries plus index setup took 0.040830 seconds. These are recorded CI wall-clock measurements, not Roblox client FPS or performance guarantees.

The current workflow also builds checksummed artifacts and runs an integration scenario. Inspect its latest result before relying on a newer commit. Studio Play, multiplayer, Wally registry publication and external adoption are not established by CI.

- [Run 46768042885](https://github.com/mendesz00/multiverse-roblox-framework/actions/runs/46768042885): five suites, two builds and checksum-verified build artifact uploaded on 305120a. Latest changes need their own CI evidence.

- [Run 46770221441](https://github.com/mendesz00/multiverse-roblox-framework/actions/runs/46770221441): six Luau suites and ten Python Skill Forge tests passed on f1bd0bf. The meta-skill structural validator passed; agent behavior remains unevaluated. Subsequent distribution changes require their own CI result.

- [Run 46771917299](https://github.com/mendesz00/multiverse-roblox-framework/actions/runs/46771917299): six Luau suites and 12 Python tests passed on 65bec75, including structural checks and draft generation across all 30 factory profiles, repeated after package extraction. Agent activation remains unevaluated.

- [Run 46772228827](https://github.com/mendesz00/multiverse-roblox-framework/actions/runs/46772228827): 20 Python tests and six Luau suites passed on 033e4cb, with selective skill export and package verification. Project Forge requires its own CI result.

- [Run 46774885436](https://github.com/mendesz00/multiverse-roblox-framework/actions/runs/46774885436): 26 Python tests, six Luau suites and all five generated project tests/builds passed on 3abb617. Studio Inspector requires its own CI run and manual installation check.

- [Run 46776072939](https://github.com/mendesz00/multiverse-roblox-framework/actions/runs/46776072939): previous suites and Studio Inspector audit, catalog, syntax and model build passed on fdba52f. Studio runtime remains pending. MCP and HTML directory require new CI evidence.

- [Run 46776869575](https://github.com/mendesz00/multiverse-roblox-framework/actions/runs/46776869575): 37 Python tests, six Luau suites, all generated projects, Studio plugin build and read-only MCP subprocess checks passed on 3015a34. Unified distribution and portability require new CI results.

- [Run 46777882243](https://github.com/mendesz00/multiverse-roblox-framework/actions/runs/46777882243): unified bundle verified (148 payload files), Linux, Windows and macOS CLI jobs all passed on 53e4dfb. New transaction and combat primitives require fresh CI evidence.
