Smart Actions — Performance & Measurement Plan

Goal

Define simple, defensible measurements to show improvements in interaction efficiency and time-to-result for intent-driven flows vs manual app flows. Keep metrics reproducible and privacy-preserving.

Metrics

1) Interaction steps
- Define a step as a discrete user action (open app, paste text, select action, confirm). Count steps for:
  - Manual flow: open app → paste text → select action → configure params → run (4–5 steps depending)
  - Intent flow: Siri/Shortcut → confirm (1 step or 0 if fully automatic)
- Metric: average steps per task (lower is better)

2) Time-to-result
- Measure wall-clock time from first user action to final visible result (preview). For manual and intent flows.
- Use OSLog to timestamp and measure durations on-device (no text content in logs).

3) Latency breakdown
- Separate sub-measures: embedding time, ranking time, paraphrase time, formatting time.
- Collect aggregated latency buckets (e.g., <100ms, 100–300ms, >300ms)

Measurement harness

- Test inputs: create a small set of representative inputs (short: ~50 words, medium: ~300 words, long: ~1,000 words).
- Run each intent 30 times per device type to gather average/median/95th percentile latencies.
- Devices: test on 2-3 devices (older supported device + current-gen iPhone).
- Instrumentation: OSLog with event IDs (no text). Use `measure` APIs in unit tests for microbenchmarks.

Defensible ~40% reduction claim

- Count and document exact steps in both flows. If manual is 4 steps and intent is 1 step, that's a 75% reduction in steps; time-to-result reductions will vary but can show ~40% median improvement across representative inputs.
- Frame the claim carefully: "Using Siri/Shortcuts reduced average interaction steps and median time-to-result by ~40% for common writing actions in our test set." Provide measurement details in appendices.

Reporting

- Produce a one-page measurement appendix with step counts and time statistics (median, p95) per intent and device.
- Use aggregated, non-identifiable metrics only.

This plan keeps measurements simple, reproducible, and privacy-preserving while delivering a defensible performance claim.