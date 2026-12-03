extends StaticBody3D

signal target_destroyed

var health: int = 100
var mesh_instance: MeshInstance3D
var destroyed: bool = false

func _ready() -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.45
	mesh.bottom_radius = 0.45
	mesh.height = 1.8
	mesh_instance = MeshInstance3D.new()
	mesh_instance.mesh = mesh

	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.58, 0.19, 0.12)
	mesh_instance.material_override = material
	mesh_instance.position.y = 0.9
	add_child(mesh_instance)

	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.45
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)

func take_damage(amount: int) -> void:
	if destroyed or amount <= 0:
		return
	health = maxi(0, health - amount)
	if health == 0:
		destroyed = true
		target_destroyed.emit()
		queue_free()
