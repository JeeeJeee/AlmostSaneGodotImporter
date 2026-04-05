@tool

extends EditorPlugin

var asgi_gltfExtension

func _enter_tree():
	asgi_gltfExtension = asgi_gltfExtension.new()
	GLTFDocument.register_gltf_document_extension(asgi_gltfExtension)
	pass


func _exit_tree():
	GLTFDocument.unregister_gltf_document_extension(asgi_gltfExtension)
	pass
