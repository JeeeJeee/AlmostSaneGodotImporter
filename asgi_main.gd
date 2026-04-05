@tool

extends EditorPlugin

var gltfExtension

func _enter_tree():
	gltfExtension = asgi_gltfExtension.new()
	GLTFDocument.register_gltf_document_extension(gltfExtension)
	pass


func _exit_tree():
	GLTFDocument.unregister_gltf_document_extension(gltfExtension)
	pass
