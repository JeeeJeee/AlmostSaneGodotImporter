@tool

class_name asgi_gltfExtension

extends GLTFDocumentExtension

const IS_COLLISION: String    = 'sge_object_is_collision_object'
const IS_BOX_COLLIDER: String = 'sge_object_is_box_collider'
const IS_CONVEX_COLLIDER: String = 'sge_object_is_convex_collider'
const COLLISION_LAYER: String = 'sge_object_collision_layer_enum'
const COLLISION_MASK: String  = 'sge_object_collision_mask_enum'

enum colliderType {BOX_COLLIDER, CONVEX_COLLIDER}

func _import_node(state, gltf_node, json, node):
	var extras = json.get('extras')
	if extras == null:
		return OK
	
	var isCollider : bool = extras.has(IS_COLLISION) and extras.get(IS_COLLISION)
	if isCollider != null and isCollider == true:
		convert_to_collider(node, extras)
		
	return OK
		
func convert_to_collider(importerMeshInstance: ImporterMeshInstance3D, json):
	if importerMeshInstance is not ImporterMeshInstance3D:
		return
	
	var collisionLayer: int = json.get(COLLISION_LAYER)
	var collisionMask: int = json.get(COLLISION_MASK)
	var collisionType: colliderType = colliderType.BOX_COLLIDER
	var isBox: bool = json.has(IS_BOX_COLLIDER) and json.get(IS_BOX_COLLIDER)
	if not isBox:
		collisionType = colliderType.CONVEX_COLLIDER
	var static_body_name: String = 'BoxCollider' if collisionType == colliderType.BOX_COLLIDER else 'ConvexCollider'

	var static_body = StaticBody3D.new()
	static_body.name = get_unique_child_name(importerMeshInstance.get_parent(), static_body_name)
	static_body.collision_layer = collisionLayer
	static_body.collision_mask = collisionMask

	var collision_shape = CollisionShape3D.new()
	collision_shape.name = get_unique_child_name(importerMeshInstance.get_parent(), 'CollisionShape')
	collision_shape.transform = importerMeshInstance.transform

	if collisionType == colliderType.BOX_COLLIDER:
		var mesh_aabb = importerMeshInstance.mesh.get_mesh().get_aabb()
		var shape = BoxShape3D.new()
		shape.size = mesh_aabb.size
		collision_shape.shape = shape
	else:
		var convexShape = importerMeshInstance.mesh.get_mesh().create_convex_shape(false)
		collision_shape.shape = convexShape
	
	var parent = importerMeshInstance.get_parent()
	if parent:
		# add the new collider to the parent
		parent.add_child(static_body)
		static_body.owner = parent.owner
		
		# adding the child has to be done down here for whatever reason
		static_body.add_child(collision_shape)
		collision_shape.owner = importerMeshInstance.owner
		
		# remove the old node
		parent.remove_child(importerMeshInstance)
		importerMeshInstance.queue_free()

func get_unique_child_name(parent: Node, base_name: String) -> String:
	var index := 0
	var name := base_name
	
	while true:
		var exists := false
		for child in parent.get_children():
			if child.name == name:
				exists = true
				break

		if not exists:
			return name

		index += 1
		name = "%s_%d" % [base_name, index]
	
	return name
