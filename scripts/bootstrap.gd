extends Node

const Campaign = preload("campaign.gd")


func _ready():
	var court := Campaign.Court.new()
	print("Court loaded: ", court.characters.size(), " characters")
	for route in Campaign.Route.values():
		var state := Campaign.new(court, route)
		print(court.characters[state.player_id].display_name, " — month ", state.turn,
			", funds ", state.funds, ", actions ", state.actions_remaining)
