extends RefCounted

const Court = preload("../data/court.gd")
const FINAL_MONTH := 16
const MONTHLY_ACTIONS := 3
const MAX_ACTIONS := FINAL_MONTH * MONTHLY_ACTIONS

enum Route { LOUIS, CLERK }
enum Phase { BRIEFING, PLAYER_ACTIONS, COURT_RESOLUTION, NPC_ACTIVITY, CONSEQUENCES }
enum Status { COURT, SUCCESSION, ENDED }
enum Warning { NONE, REIGN_APPROACHING_END, FINAL_REMINDER }
enum Tier { HOSTILE, WARY, NEUTRAL, RECEPTIVE, TRUSTED }

const WARNINGS := {11: Warning.REIGN_APPROACHING_END, 15: Warning.FINAL_REMINDER}


# Content systems supply IDs for the current month's player-visible items.
class Briefing:
	var assignments: Array[StringName] = []
	var petitions: Array[StringName] = []
	var invitations: Array[StringName] = []
	var deadlines: Array[StringName] = []
	var known_changes: Array[StringName] = []


class Relationship:
	var source_id: StringName
	var target_id: StringName
	var tier: Tier

	func _init(source: StringName, target: StringName, standing: Tier):
		source_id = source
		target_id = target
		tier = standing


class Condition:
	var id: StringName
	var participant_ids: Array[StringName]

	func _init(key: StringName, participants: Array[StringName]):
		id = key
		participant_ids = participants.duplicate()


var court: Court
var route: Route
var player_id: StringName
var briefing := Briefing.new()
var turn := 1
var phase := Phase.BRIEFING
var status := Status.COURT
var actions_remaining := MONTHLY_ACTIONS
var monthly_income: int
var fund_cap: int
var funds: int:
	set(value):
		funds = clampi(value, 0, fund_cap)

var warning: Warning:
	get:
		return WARNINGS.get(turn, Warning.NONE) if status == Status.COURT else Warning.NONE

# Scenario flags and interaction history belong to this route only.
var opportunities: Dictionary[StringName, bool] = {}
var pursued_leads: Array[StringName] = []
var submissions: Dictionary[StringName, String] = {}

# Missing ties have no assigned tier. Conditions can involve more than two people.
var relationships: Array[Relationship] = []
var access: Array[Condition] = []
var promises: Array[Condition] = []
var debts: Array[Condition] = []
var endorsements: Array[Condition] = []
var evidence: Array[Condition] = []


func _init(shared_court: Court, selected_route: Route):
	court = shared_court
	route = selected_route
	match route:
		Route.LOUIS:
			player_id = &"louis"
			monthly_income = 2
			fund_cap = 6
			funds = 3
		Route.CLERK:
			player_id = &"clerk"
			monthly_income = 1
			fund_cap = 4
			funds = 2


func _in_phase(expected: Phase) -> bool:
	return status == Status.COURT and phase == expected


func begin_player_actions() -> bool:
	if not _in_phase(Phase.BRIEFING):
		return false
	phase = Phase.PLAYER_ACTIONS
	return true


# Check the original type before GDScript can truncate a fractional cost.
func consume_action(cost: Variant = 1) -> bool:
	if not _in_phase(Phase.PLAYER_ACTIONS) or typeof(cost) != TYPE_INT:
		return false
	if cost <= 0 or cost > actions_remaining:
		return false
	actions_remaining -= int(cost)
	return true


# Explicit even at zero so the final interaction can complete before resolution.
func end_player_actions() -> bool:
	if not _in_phase(Phase.PLAYER_ACTIONS):
		return false
	actions_remaining = 0
	phase = Phase.COURT_RESOLUTION
	return true


# Future resolvers complete their work before calling the corresponding finish method.
func finish_court_resolution() -> bool:
	if not _in_phase(Phase.COURT_RESOLUTION):
		return false
	phase = Phase.NPC_ACTIVITY
	return true


func finish_npc_activity() -> bool:
	if not _in_phase(Phase.NPC_ACTIVITY):
		return false
	phase = Phase.CONSEQUENCES
	return true


func finish_month() -> bool:
	if not _in_phase(Phase.CONSEQUENCES):
		return false
	if turn == FINAL_MONTH:
		status = Status.SUCCESSION
		actions_remaining = 0
	else:
		turn += 1
		briefing = Briefing.new()
		phase = Phase.BRIEFING
		actions_remaining = MONTHLY_ACTIONS
		funds += monthly_income
	return true
