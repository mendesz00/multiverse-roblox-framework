# API reference

All APIs are intended for trusted code. None authorizes remote requests or persists data.

- Cooldown.new(duration, clock?): tryAcquire(key) returns accepted, remaining; remaining(key); clear(key); prune().
- RateLimiter.new(capacity, refillPerSecond, clock?): allow(key, cost?) returns accepted, retrySeconds; clear(key). Clear departing players.
- StateMachine.new(initial, transitions): getState(); dispatch(event) returns accepted, newState, previousState when successful.
- Combat.damage(attack, defense, multiplier?): finite nonnegative damage. Combat.apply(health, maxHealth, damage) returns remaining, applied, defeated.
- UtilityAI.choose(actions, context): ordered array of {id, score(context), eligible?(context)}; returns id, score or nil. Callbacks must be pure and non-yielding.
- Inventory.new(capacity): add(id, quantity), remove(id, quantity), snapshot(). In-memory, not transactional across stores.
- Party.new(leader, capacity): add(actor, member), leave(member), snapshot(). Caller verifies consent, global membership and session ownership.
- WeightedChoice.pick(entries, random): array of {id, weight}, random returns [0,1). No cryptographic randomness or pity system.
- WorkQueue.new(capacity): push(job), size(), drain(limit) returns processed, errors. Jobs must not yield. Limit counts jobs, not elapsed time.
- PhaseTracker.new(descendingThresholds): update(healthFraction) returns current phase and crossed phases. Healing does not rewind.
- GridNoise.sample(x,z,seed): integer inputs bounded to +/- 1,000,000; deterministic value in [0,1). Not smooth terrain or cryptographic noise.

Constructors reject malformed configurations. Modules use mutable instances; treat internal fields as private. No API stability is promised before 1.0.

- Equipment.aggregate(base, equipped, catalog): computes additive stats using validated slot compatibility; caller validates ownership.
- AnimationPlan.select(intents): ordered animation intents with name, priority, and active fields; first active intent wins ties. Does not load animation assets.
- Spacing.step(x,z,tx,tz,distance,maxStep): bounded planar approach or retreat; does not handle collision or pathfinding.
- GridLayout.columns(width,minCell,gap,maxColumns): returns column count and cell width for UI adapters.

- FixedStep.new(interval,maxSteps): advance(dt,callback) returns steps, droppedSeconds, interpolationAlpha; consumes a tick before callback, resets busy on failure. Non-yielding callbacks only.
- SpatialHash.new(cellSize,capacity): upsert(id,x,z), remove(id), query(x,z,radius) returns sorted ids. Query scans at most 4096 cells. Positions and identifiers are caller-owned.
- StatusEffects.new(capacity): advance(tick) returns sorted expired ids; apply(id,durationTicks) refreshes without shortening; remaining(id); remove(id).
- ReplayWindow.new(maxAdvance): accept(sequence) rejects stale, duplicate or excessively large jumps. Use one instance per trusted session/stream.
- WorkQueue now uses a bounded ring buffer and defers newly enqueued work to the next drain.

## Transaction and combat primitives

- TransactionLedger.new(initial, receiptLimit): copies up to 1000 account balances, integer 0–1e9. transfer(receipt,from,to,amount) returns true,"applied" or true,"duplicate" for identical successful receipt; false with reason for conflicts or failed checks. Receipt capacity fails closed, never evicts. Failed requests are not cached. balance(account) and snapshot() return values/copy. In-memory only; no durable or cross-server exactly-once guarantee.
- HitRegistry.new(maxAttacks,maxTargets): advance(tick) expires attacks; begin(id,lifetime) registers a unique active ID; claim(attackId,targetId) allows a target once. Use fresh server IDs and authoritative geometry, permission and timing checks first. Does not authenticate or apply damage.
- PityCounter.new(probability,guarantee,misses?): roll(trustedRandom) returns success,forced,misses; guarantee triggers on the Nth consecutive attempt without success. Forced roll does not call RNG. Use non-yielding trusted RNG. Persist state and grant reward atomically outside this primitive.
- ActionTimeline.new(startup,active,recovery): begin(), advance(tick), phase(), cancel(). Half-open phase intervals; only startup cancellation allowed. Caller owns interruption policies, authoritative hit detection and animation.
