extends SkeletonModifier3D
## Holds bones pointing a set way whatever the animation is doing, such as the arm that
## holds up an umbrella.

## For each bone, [the next bone along, the way it should point in the body's own space].
## List upper arms before forearms.
var aims := {}


func _process_modification() -> void:
	for bone: String in aims:
		aim(get_skeleton(), bone, aims[bone][0], aims[bone][1])


## Turns `bone` so that `next` lies in the `wanted` direction from it.
static func aim(skeleton: Skeleton3D, bone: String, next: String, wanted: Vector3) -> void:
	var index := skeleton.find_bone(bone)
	var pose := skeleton.get_bone_global_pose(index)
	var now := skeleton.get_bone_global_pose(skeleton.find_bone(next)).origin - pose.origin
	var direction := skeleton.transform.basis.inverse() * wanted
	var turned := Basis(Quaternion(now.normalized(), direction.normalized())) * pose.basis
	var parent := skeleton.get_bone_global_pose(skeleton.get_bone_parent(index))
	skeleton.set_bone_pose_rotation(index, (parent.basis.inverse() * turned).get_rotation_quaternion())
