extends SkeletonModifier3D
# turns a person's neck and head toward something, such as the plane
var target := Vector3.ZERO
var amount := 0.0
var bones: Array = []
var fwd := Vector3.BACK
func _process_modification_with_delta(_d: float) -> void:
	if amount <= 0.01: return
	var sk := get_skeleton()
	if bones.is_empty():
		for n in ["Bip01 Neck", "Bip01 Head"]:
			for i in sk.get_bone_count():
				if sk.get_bone_name(i).replace("_", " ") == n: bones.append(i)
	for i in bones:
		var g := sk.get_bone_global_pose(i); var to := (sk.global_transform.affine_inverse() * target - g.origin).normalized(); var rest := sk.get_bone_global_rest(i).basis.get_rotation_quaternion(); var now: Vector3 = (g.basis.get_rotation_quaternion() * rest.inverse()) * fwd
		var ax := now.cross(to)
		if ax.length() < 0.001: continue
		var an: float = clampf(now.angle_to(to), 0, 0.62) * amount * 0.62; g.basis = Basis(ax.normalized(), an) * g.basis; sk.set_bone_global_pose(i, g)
