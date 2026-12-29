extends RefCounted
# Um único atlas por aparência ativa. Direção esquerda é o espelho do perfil.
const Catalog=preload("res://scripts/art_catalog.gd")
const HEADS=preload("res://assets/v3/heads.png")
var signature:=""
var cached:Texture2D
var original:Dictionary={}
var heads:Image
var action_cache:Dictionary={}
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
	for n in range(6):
		var x:=n*128
		var y:int=[52,51,51,49,52,53][n]
		var center:int=[64,65,64,64,68,75][n]
		# Retain the original outfit and its walking frames.
		output.fill_rect(Rect2i(x,0,128,y+2),Color.TRANSPARENT)
		var head:=colored_head(g,n/2)
		output.blend_rect(head,Rect2i(0,0,52,45),Vector2i(x+center-26,y-39))
	cached=ImageTexture.create_from_image(output)
	signature=key
	return cached

func colored_head(g,direction:int)->Image:
	if heads==null:
		heads=HEADS.get_image()
		heads.convert(Image.FORMAT_RGBA8)
	var skin:=Color(g.SKINS[g.skin_index])
	var hair:=Color(g.HAIRS[g.hair_color])
	var head:=heads.get_region(Rect2i(direction*64,g.hair_style*56,64,56))
	for j in range(56):
		for i in range(64):
			var px:=head.get_pixel(i,j)
			if px.a<0.05: continue
			var face:=direction!=1 and j>24 and px.r>px.b*1.45 and px.r>0.34 and px.g>px.b*1.1
			var tint:=skin*(px.r/0.9) if face else hair*(px.get_luminance()*3.0)
			var mix_color:=px.lerp(tint,0.89 if face else 0.76)
			mix_color.a=px.a
			head.set_pixel(i,j,mix_color)
	head.resize(52,45,Image.INTERPOLATE_LANCZOS)
	return head

# Combat sheets are not the same pose as the walking atlas. Each cell has
# a head anchor relative to its own body, including the lower fall pose.
func combat_atlas(g,kind:String,base:Texture2D)->Texture2D:
	if base==null or g.illustrated_avatar: return base
	var key:="%s/%s/%d/%d/%d"%[id(g),kind,g.hair_style,g.hair_color,g.skin_index]
	if action_cache.has(key): return action_cache[key]
	if action_cache.size()>12: action_cache.clear()
	var output:Image=base.get_image().duplicate()
	output.convert(Image.FORMAT_RGBA8)
	var centers:Array=[64,65,64,64,68,75]
	var bottoms:Array=[52,52,52,52,52,52]
	var directions:Array=[0,0,1,1,2,2]
	if kind=="state":
		centers=[65,49,64,82,52,98]
		bottoms=[57,44,115 if g.female else 54,61,43,109]
		directions=[0,0,0,2,2,2]
	elif kind=="rear":
		centers=[64,50,64]
		bottoms=[48,48,78]
		directions=[1,1,1]
	if id(g)=="sheeps":
		if kind=="state":
			centers=[56,69,47,67,53,94]
			bottoms=[63,55,117,62,50,117]
		elif kind=="rear":
			centers=[60,70,84]
			bottoms=[53,52,98]
	# Nas poses inclinadas a cabeça acompanha o corpo. Preservar toda a
	# silhueta, inclusive mãos diante do rosto, e mudar apenas a paleta.
	if kind in ["state","rear"]:
		var hair:=Color(g.HAIRS[g.hair_color])
		for n in range(centers.size()):
			var cx:int=n*128+centers[n]
			var cy:int=bottoms[n]-23
			for y in range(maxi(0,cy-30),mini(128,cy+25)):
				for x in range(maxi(n*128,cx-32),mini(n*128+128,cx+32)):
					if Vector2(x-cx,y-cy).length_squared()>900: continue
					var pixel:=output.get_pixel(x,y)
					if pixel.a<0.1 or pixel.r<0.12 or pixel.r>0.53 or pixel.b>pixel.r or pixel.g>pixel.r*0.87: continue
					var tinted:=pixel.lerp(hair*(pixel.get_luminance()*2.6),0.7)
					tinted.a=pixel.a
					output.set_pixel(x,y,tinted)
		var pose:=ImageTexture.create_from_image(output)
		action_cache[key]=pose
		return pose
	for n in range(centers.size()):
		var head:=colored_head(g,directions[n])
		var center:int=centers[n]
		var bottom:int=bottoms[n]
		# Only replace the head zone: weapons and arms outside it remain intact.
		var left:=clampi(center-32,0,127)
		var top:=maxi(0,bottom-60)
		var right:=mini(128,center+32)
		output.fill_rect(Rect2i(n*128+left,top,right-left,bottom-top+1),Color.TRANSPARENT)
		output.blend_rect(head,Rect2i(0,0,52,45),Vector2i(n*128+center-26,mini(83,bottom-40)))
	var result:=ImageTexture.create_from_image(output)
	action_cache[key]=result
	return result
