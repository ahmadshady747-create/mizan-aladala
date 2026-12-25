extends RefCounted
## Cases — واجهة القضايا الخمسين (5 فصول × 10 قضايا، القضية العاشرة في كل فصل هي القضية الكبرى)

const Part1 = preload("res://scripts/cases_part1.gd")
const Part2 = preload("res://scripts/cases_part2.gd")
const Part3 = preload("res://scripts/cases_part3.gd")


static func all() -> Array:
	var raw: Array = []
	raw.append_array(Part1.all())
	raw.append_array(Part2.all())
	raw.append_array(Part3.all())
	var ordered: Array = []
	for ch in range(1, 6):
		var majors: Array = []
		for c in raw:
			if int(c.get("chapter", 1)) != ch:
				continue
			if bool(c.get("is_major", false)):
				majors.append(c)
			else:
				ordered.append(c)
		ordered.append_array(majors)
	return ordered
