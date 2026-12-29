extends RefCounted
# Um único atlas por aparência ativa. Direção esquerda é o espelho do perfil.
const Catalog=preload("res://scripts/art_catalog.gd")
const HEADS=preload("res://assets/v3/heads.png")
var signature:=""
var cached:Texture2D
var original:Dictionary={}
var heads:Image
func id(g)->String:
	return ["sheeps","bears","eagles","tigers"][g.team]+("_f" if g.female else "")

func atlas(g)->Texture2D:
	var name:=id(g)
	var base:Texture2D=Catalog.get_texture("v3","hero_"+name)
	if g.illustrated_avatar: return base
	var key:="%s/%d/%d/%d"%[name,g.hair_style,g.hair_color,g.skin_index]
	if signature==key: return cached
	if not original.has(name):
		var src:=base.get_image()
		src.convert(Image.FORMAT_RGBA8)
		original[name]=src
	if heads==null:
		heads=HEADS.get_image()
		heads.convert(Image.FORMAT_RGBA8)
	var output:Image=original[name].duplicate()
	var skin:=Color(g.SKINS[g.skin_index])
	var hair:=Color(g.HAIRS[g.hair_color])
	for n in range(6):
		var x:=n*128
		var y:int=[48,47,47,45,48,49][n]
		var center:int=[64,65,64,64,68,75][n]
		# Retain the original outfit and its walking frames.
		output.fill_rect(Rect2i(x,0,128,y-5),Color.TRANSPARENT)
		var head:=heads.get_region(Rect2i((n/2)*64,g.hair_style*56,64,56))
		for j in range(56):
			for i in range(64):
				var px:=head.get_pixel(i,j)
				if px.a<0.05: continue
				var face:=n/2!=1 and j>24 and px.r>px.b*1.45 and px.r>0.34 and px.g>px.b*1.1
				var tint:=skin*(px.r/0.9) if face else hair*(px.get_luminance()*3.0)
				var mix_color:=px.lerp(tint,0.89 if face else 0.76)
				mix_color.a=px.a
				head.set_pixel(i,j,mix_color)
		head.resize(52,45,Image.INTERPOLATE_LANCZOS)
		output.blend_rect(head,Rect2i(0,0,52,45),Vector2i(x+center-26,y-45))
	cached=ImageTexture.create_from_image(output)
	signature=key
	return cached
