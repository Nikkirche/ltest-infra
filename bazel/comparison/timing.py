"""Estimate recurring round costs from paired process invocations."""

from statistics import median


def measure_sample(order, rounds, run, *, timed=True):
    """Keep full-run verdicts and logs independent of the timing baseline."""
    sample = {tool: run(tool, rounds, "") for tool in order}
    if not timed or rounds == 1 or not all(
            full.get("verdict", full.get("status")) == "complete" for full in sample.values()):
        return sample

    for tool, full in sample.items():
        one = run(tool, 1, "-one-round")
        full["one_round"] = one
        if one.get("verdict", one.get("status")) == "complete":
            cost = (full["seconds"] - one["seconds"]) / (rounds - 1)
            full["round_seconds"] = cost
            full["startup_seconds"] = one["seconds"] - cost
    return sample


def round_summary(samples, reference):
    """Take medians of paired differences, keeping noisy samples signed."""
    tools = ("ltest", reference)
    if any("round_seconds" not in sample[tool] for sample in samples for tool in tools):
        return {}
    estimates = {
        f"{tool}_{field}": median(sample[tool][field] for sample in samples)
        for tool in tools for field in ("round_seconds", "startup_seconds")
    }
    ltest = estimates["ltest_round_seconds"]
    other = estimates[f"{reference}_round_seconds"]
    if min(ltest, other) > 0:
        estimates[f"ltest_over_{reference}_round"] = ltest / other
    return estimates


def round_columns(case, reference):
    if "ltest_round_seconds" not in case:
        return "—"
    ratio = case.get(f"ltest_over_{reference}_round")
    if ratio is None:
        return "noise"
    ltest = case["ltest_round_seconds"] * 1e6
    other = case[f"{reference}_round_seconds"] * 1e6
    return f"{ltest:.2f} / {other:.2f} ({ratio:.2f}x)"
