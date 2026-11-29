extends RefCounted
class_name PlayerImpactModel

## Converts landing velocity into a short, readable body-compression response.
## Values are intentionally bounded so high falls remain controllable.

const MIN_IMPACT_SPEED := 80.0
const MAX_IMPACT_SPEED := 650.0
const MIN_RECOVERY_DURATION := 0.12
const MAX_RECOVERY_DURATION := 0.30
const MIN_COMPRESSION := 0.65
const MAX_COMPRESSION := 4.6

func evaluate_landing(impact_speed: float) -> Vector2:
	var safe_impact := 0.0 if is_nan(impact_speed) or is_inf(impact_speed) else maxf(impact_speed, 0.0)
	var normalized_impact := clampf((safe_impact - MIN_IMPACT_SPEED) / (MAX_IMPACT_SPEED - MIN_IMPACT_SPEED), 0.0, 1.0)
	var eased_impact := normalized_impact * normalized_impact * (3.0 - 2.0 * normalized_impact)
	var duration := lerpf(MIN_RECOVERY_DURATION, MAX_RECOVERY_DURATION, eased_impact)
	var compression := lerpf(MIN_COMPRESSION, MAX_COMPRESSION, eased_impact)
	return Vector2(duration, compression)
