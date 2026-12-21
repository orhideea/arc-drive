extends SkeletonModifier3D
## Brings the feet in under the hips when someone stands about. The animation library's
## idles all share a wide fighting stance, with one foot far behind, which looks stiff
## on people just standing around. Each leg is turned as a whole at the hip, so the knee
## keeps its bend, and the foot is kept flat on the ground.
## Person turns this on (influence 1) for relaxed idles and off for everything else.

## Where each foot goes, on the body's own floor (the body faces +Z).
const FEET := {"l": Vector2(0.17, 0.08), "r": Vector2(-0.17, -0.07)}


func _process_modification() -> void:
	var skeleton := get_skeleton()
	for side: String in FEET:
		move_foot(skeleton, side, FEET[side])


func move_foot(skeleton: Skeleton3D, side: String, target: Vector2) -> void:
	var thigh := skeleton.find_bone("thigh_" + side)
	var calf := skeleton.find_bone("calf_" + side)
	var foot := skeleton.find_bone("foot_" + side)
	var hip := skeleton.get_bone_global_pose(thigh)
	var foot_before := skeleton.get_bone_global_pose(foot)

	# Turn the leg at the hip so it points down at the new spot, keeping its length.
	var leg := foot_before.origin - hip.origin
	var across := Vector2(target.x - hip.origin.x, target.y - hip.origin.z)
	var drop := sqrt(maxf(leg.length_squared() - across.length_squared(), 0.0))
	var wanted := Vector3(across.x, -drop, across.y)
	var turn := Basis(Quaternion(leg.normalized(), wanted.normalized()))
	var thigh_after := Transform3D(turn * hip.basis, hip.origin)
	var hip_parent := skeleton.get_bone_global_pose(skeleton.get_bone_parent(thigh))
	skeleton.set_bone_pose_rotation(thigh, (hip_parent.basis.inverse() * thigh_after.basis).get_rotation_quaternion())

	# Undo the turn on the foot, so it stays flat.
	var calf_after := thigh_after * skeleton.get_bone_pose(calf)
	skeleton.set_bone_pose_rotation(foot, (calf_after.basis.inverse() * foot_before.basis).get_rotation_quaternion())
