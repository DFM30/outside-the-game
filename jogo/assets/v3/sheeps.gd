extends RefCounted
const ACTIONS={"parado":[4,5],"corrida":[6,11],"golpe1":[5,16],"golpe2":[5,16],"golpe3":[5,13],"esquiva":[4,19],"dano":[2,9],"queda":[5,7]}
static func build()->SpriteFrames:
	var frames:=SpriteFrames.new()
	frames.remove_animation("default")
	for direction in ["baixo","cima","direita"]:
		for action in ACTIONS:
			var key:String=action+"_"+direction
			var sheet=load("res://assets/v3/sheeps_"+key+".png")
			frames.add_animation(key)
			frames.set_animation_speed(key,ACTIONS[action][1])
			frames.set_animation_loop(key,action in ["parado","corrida"])
			for i in range(ACTIONS[action][0]):
				var tile:=AtlasTexture.new()
				tile.atlas=sheet
				tile.region=Rect2(i*128,0,128,128)
				frames.add_frame(key,tile)
	return frames
