# Reproducible performance checks

Run `lune run benchmarks/run.luau` locally. Results vary with CPU, runtime, GC and workload. The script reports wall-clock elapsed time for queue and spatial workloads and does not claim Roblox client FPS. For production, record Roblox Studio MicroProfiler captures and test on low-end Android hardware.

Do not compare absolute results across different hosts without documenting the environment.
