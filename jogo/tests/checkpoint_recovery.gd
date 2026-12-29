extends SceneTree
const Checkpoints=preload("res://scripts/checkpoints.gd")
var errors:=0
func _initialize(): call_deferred("run")
func check(ok:bool,title:String):
	print(title," / ",ok)
	if not ok: errors+=1
func run():
	var path:="user://rc3_recovery_fixture.cfg"
	var first:=ConfigFile.new()
	first.set_value("journey","stage",2)
	first.set_value("journey","name","Fixture")
	check(Checkpoints.commit(first,path)==OK,"ConfigFile inicial")
	check(Checkpoints.mirror_json(first,path)==OK,"Espelho JSON")
	check(Checkpoints.commit(first,path)==OK,"Backup válido")
	var partial:=ConfigFile.new()
	partial.set_value("journey","name","Arquivo incompleto")
	partial.save(path)
	var restored:=Checkpoints.read(path)
	check(restored!=null and restored.get_value("journey","stage")==2,"Arquivo incompleto recuperado via JSON")
	DirAccess.remove_absolute(path+".json")
	restored=Checkpoints.read(path)
	check(restored!=null and restored.get_value("journey","stage")==2,"Arquivo incompleto recuperado via backup")
	check(Checkpoints.commit(partial,path)!=OK,"Impedir promoção de save incompleto")
	for suffix in ["",".bak",".json",".tmp"]: DirAccess.remove_absolute(path+suffix)
	quit(errors)
