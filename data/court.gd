extends RefCounted

enum Category { PLAYABLE, MAJOR, MINOR }

class Character:
	var id: StringName
	var display_name: String
	var role: String
	var category: Category
	var goal_direction: String

	func _init(key: StringName, label: String, office: String, kind: Category, goal: String):
		id = key
		display_name = label
		role = office
		category = kind
		goal_direction = goal


# Shared definitions only. The inactive protagonist retains their roster category.
var characters: Dictionary[StringName, Character] = {}


func _init():
	_add(&"louis", "Louis", "Prince Louis, expected heir", Category.PLAYABLE,
		"Become king.")
	_add(&"clerk", "Royal chancery clerk", "Royal chancery clerk", Category.PLAYABLE,
		"Secure appointment to the incumbent’s seat as maître des requêtes.")
	_add(&"king", "The king", "King", Category.MAJOR,
		"Maintain Crown stability and put his sons to royal service.")
	_add(&"queen", "The queen", "Queen", Category.MAJOR,
		"Protect François and her household’s influence.")
	_add(&"charles", "Charles", "Younger prince and rival claimant", Category.MAJOR,
		"Strengthen his military standing while serving the Crown.")
	_add(&"francois", "François", "Youngest prince and rival claimant", Category.MAJOR,
		"Build his court position with the queen’s support and protect his future.")
	_add(&"incumbent", "Incumbent maître des requêtes", "Maître des requêtes", Category.MAJOR,
		"Complete important work, delegate cases and identify a successor.")
	_add(&"rival", "Principal rival for the seat", "Provincial legal officer", Category.MAJOR,
		"Strengthen the appointment case through work and sponsors.")
	_add(&"hugues", "Hugues de Villeroy", "Chancellor", Category.MAJOR,
		"Preserve lawful continuity and advise on candidates and succession.")
	_add(&"pierre", "Pierre Briconnet", "Senior Royal Secretary", Category.MAJOR,
		"Keep chancery work accurate and moving and delegate to trusted clerks.")
	_add(&"arnaud", "Arnaud de La Trémoille", "Marshal", Category.MAJOR,
		"Support military readiness and a capable command candidate.")
	_add(&"alienor", "Aliénor de Harcourt", "Senior Lady of the Queen’s Household", Category.MAJOR,
		"Protect the queen’s household, support François and cultivate court ties.")
	_add(&"etienne", "Étienne Roussel", "Chancery colleague", Category.MINOR,
		"Gain recognition from senior clerks.")
	_add(&"geoffroy", "Geoffroy de Savoisy", "Palace Usher", Category.MINOR,
		"Maintain reliable schedules and proper procedure.")
	_add(&"marguerite", "Marguerite de Rohan", "Attendant in the Queen’s Household", Category.MINOR,
		"Handle petitions reaching the queen and notice whether courtiers keep promises.")
	_add(&"martin", "Martin Aubry", "Town Magistrate", Category.MINOR,
		"Seek Crown protection for the town’s privileges.")
	_add(&"jehan", "Jehan Paret", "Royal Toll Collector", Category.MINOR,
		"Defend his post in the toll dispute.")
	_add(&"raoul", "Raoul de Brézé", "Military Candidate for Governor", Category.MINOR,
		"Seek the governorship with military backing.")
	_add(&"antoine", "Antoine de Brissac", "Court Candidate for Governor", Category.MINOR,
		"Seek the governorship with the queen’s household behind him.")
	characters.make_read_only()


func _add(id: StringName, label: String, role: String, category: Category, goal: String):
	characters[id] = Character.new(id, label, role, category, goal)
