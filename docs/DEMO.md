# Interactive training demo

The sample place contains a floor, spawn and training construct created with ordinary Roblox parts. Walk within ten studs and activate the Strike prompt. Four valid strikes defeat the construct, award one in-memory token to the last attacker and reset the encounter after 30 simulation ticks. The demo is shared across players in one server. No private game assets, purchases, external requests, DataStore access or custom remotes are used.

## Manual acceptance tests (not yet executed in Studio)

1. Open the CI-built demo.rbxlx in an isolated Studio session and start Play.
2. Check that the floor, spawn, target, label and prompt appear without Output errors.
3. Strike the target four times at intervals greater than 0.8 seconds. Observe health and phase changes, then defeat.
4. Verify the TrainingTokens attribute increments once and that the target resets after approximately three simulation seconds (catch-up time may be dropped during a stall).
5. Start a local server with two clients. Both should see the shared health and only the final attacker should receive the token.
6. Move behind an obstruction or outside activation range and confirm the server refuses the strike.
7. Leave and rejoin; in-memory tokens reset and per-player limiter state is cleared.
8. Record Studio version, OS, screenshots and actual results in an issue. Report failures rather than marking steps complete by inspection.

CI checks the source and Rojo build, not actual ProximityPrompt or Roblox network behavior. This is an educational integration example, not a production combat system.
