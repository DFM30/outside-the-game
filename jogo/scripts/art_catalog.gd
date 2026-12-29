extends RefCounted
## Cache compartilhado para impedir que uma textura usada em _draw seja descartada.
static var textures:Dictionary={}
static func get_texture(folder:String,name:String)->Texture2D:
	var path:="res://assets/"+folder+"/"+name+".png"
	if not textures.has(path):
		if not ResourceLoader.exists(path): return null
		textures[path]=load(path)
	return textures[path]
static func item(name:String,fallback_folder:String)->Texture2D:
	var tex:=get_texture("v3","item_"+name)
	return tex if tex!=null else get_texture(fallback_folder,name)
