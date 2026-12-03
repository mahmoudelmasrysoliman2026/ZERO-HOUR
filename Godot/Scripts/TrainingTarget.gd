extends StaticBody3D

var health := 100
var mesh_instance: MeshInstance3D

func _ready() -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.45
	mesh.bottom_radius = 0.45
	mesh.height = 1.8
	mesh_instance = MeshInstance3D.new()
	mesh_instance.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.58, 0.19, 0.12)
	mesh_instance.material_override = mat
	mesh_instance.position.y = 0.9
	add_child(mesh_instance)
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.45
	capsule.height = 1.8
	shape.shape = capsule
	shape.position.y = 0.9
	add_child(shape)

func take_damage(amount: int) -> void:
	health -= amount
	if health <= 0:
		queue_free()
