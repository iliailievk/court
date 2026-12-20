extends RefCounted

const Campaign = preload("campaign.gd")

enum Kind { CONSULT, SEEK_ACCESS, PURSUE_LEAD, NEGOTIATE, SUBMIT, COUNCIL_OR_ASSIGNMENT }
enum Expense { FREE, MINOR, SUBSTANTIAL }

# IDs refer to campaign-local facts. Authority can be scoped to a single task.
class Requirements:
	var roles: Array[StringName] = []
	var authority: StringName
	var access: StringName
	var required_leads: Array[StringName] = []
	var facts: Dictionary[StringName, bool] = {}
	var requirement: String
	var seek_action: StringName

	func relevant(s: Campaign) -> bool:
		if not roles.is_empty() and not roles.has(s.player_id):
			return false
		for lead in required_leads:
			if not s.pursued_leads.has(lead):
				return false
		for key in facts:
			if s.opportunities.get(key, false) != facts[key]:
				return false
		return true

	func permitted(s: Campaign) -> bool:
		if authority != &"" and not s.opportunities.get(authority, false):
			return false
		if access == &"":
			return true
		for entry in s.access:
			if entry.id == access and entry.participant_ids.has(s.player_id):
				return true
		return false


class Outcome:
	var requires := Requirements.new()
	var refused := false
	var explanation: String
	var cause: String
	var changes: Array[String] = []
	var opportunities: Dictionary[StringName, bool] = {}
	var relationships: Array[Campaign.Relationship] = []
	var grants: Dictionary[StringName, Campaign.Condition] = {}


class Approach:
	var label: String
	var expense := Expense.FREE
	var requires := Requirements.new()
	# First matching response wins. A missing response rejects the commitment.
	var responses: Array[Outcome] = []


class Action:
	var kind: Kind = -1 as Kind
	var title: String
	var reason: String
	var people: Array[StringName] = []
	var stakes: String
	var opens_on := 1
	var deadline := 0
	var expiry: String
	var requires := Requirements.new()
	var options: Dictionary[StringName, Approach] = {}
	# Submission references lead action IDs. Omit for a standalone decision.
	var leads: Array[StringName] = []


# The keys are globally stable action IDs, shared by both routes.
var actions: Dictionary[StringName, Action] = {}


func _response(s: Campaign, option: Approach) -> Outcome:
	for result in option.responses:
		if result != null and result.requires.relevant(s) and result.requires.permitted(s):
			return result
	return null


func _notice(gate: Requirements, notices: Array) -> void:
	notices.append({"message": gate.requirement, "seek_action": gate.seek_action})


# Only expose presentation data. Never hand a view references to pending effects.
func preview(s: Campaign) -> Dictionary:
	var available := {}
	var notices := []
	var view := {"actions": available, "notices": notices}
	if s.status != Campaign.Status.COURT or s.phase != Campaign.Phase.PLAYER_ACTIONS:
		return view
	for id in actions:
		var action := actions[id]
		if action == null or id == &"" or not action.requires.relevant(s):
			continue
		if action.requires.roles.is_empty() or not Kind.values().has(action.kind):
			continue
		if s.turn < action.opens_on:
			continue
		if s.pursued_leads.has(id) or s.submissions.has(id):
			continue
		if action.deadline > 0 and s.turn > action.deadline:
			notices.append({"message": action.expiry, "seek_action": &""})
			continue
		if not action.requires.permitted(s):
			_notice(action.requires, notices)
			continue
		if s.actions_remaining <= 0:
			continue
		var choices := {}
		var affordable := false
		for key in action.options:
			var option := action.options[key]
			if option == null or key == &"" or not option.requires.relevant(s):
				continue
			if not option.requires.permitted(s):
				_notice(option.requires, notices)
				continue
			if not Expense.values().has(option.expense):
				continue
			var response := _response(s, option)
			if response == null or not _valid(s, response):
				continue
			if option.expense != Expense.FREE and response.grants.has(&"endorsements"):
				continue
			var enough := s.funds >= option.expense
			affordable = affordable or enough
			choices[key] = {"label": option.label, "funds": option.expense, "affordable": enough}
		if affordable:
			var remaining := action.leads.duplicate()
			for lead in s.pursued_leads:
				remaining.erase(lead)
			available[id] = {
				"title": action.title, "kind": action.kind, "reason": action.reason,
				"people": action.people.duplicate(), "stakes": action.stakes,
				"deadline": action.deadline, "action_cost": 1, "options": choices,
				"unresolved_leads": remaining,
			}
	for notice in notices:
		if not available.has(notice.seek_action):
			notice.seek_action = &""
	return view


const CONDITIONS := [&"access", &"promises", &"debts", &"endorsements", &"evidence"]


func _valid(s: Campaign, result: Outcome) -> bool:
	if result.explanation.strip_edges().is_empty() or result.cause.strip_edges().is_empty():
		return false
	for group in result.grants:
		var grant := result.grants[group]
		if not CONDITIONS.has(group) or grant == null or grant.id == &"":
			return false
	for tie in result.relationships:
		if tie == null or not Campaign.Tier.values().has(tie.tier):
			return false
		if not s.court.characters.has(tie.source_id) or not s.court.characters.has(tie.target_id):
			return false
	return true


func _apply(s: Campaign, result: Outcome) -> void:
	s.opportunities.merge(result.opportunities, true)
	for group in result.grants:
		var grant := result.grants[group]
		var records: Array = s.get(group)
		for old in records:
			if old.id == grant.id:
				records.erase(old)
				break
		records.append(Campaign.Condition.new(grant.id, grant.participant_ids))
	for tie in result.relationships:
		for old in s.relationships:
			if old.source_id == tie.source_id and old.target_id == tie.target_id:
				s.relationships.erase(old)
				break
		s.relationships.append(Campaign.Relationship.new(tie.source_id, tie.target_id, tie.tier))


func commit(s: Campaign, id: StringName, key: StringName, uncertainty: String = "") -> Dictionary:
	# Rebuild from current state, ignoring any stale or edited presentation data.
	var offers: Dictionary = preview(s).actions
	if not offers.has(id) or not offers[id].options.has(key):
		return {"committed": false, "error": "Action or approach unavailable."}
	var action := actions[id]
	var option := action.options[key]
	if option.expense > s.funds:
		return {"committed": false, "error": "Insufficient funds."}
	var result := _response(s, option)
	if result == null:
		return {"committed": false, "error": "Invalid response."}
	if not s.consume_action():
		return {"committed": false, "error": "Cannot spend an action."}
	s.funds -= option.expense
	_apply(s, result)
	if action.kind == Kind.PURSUE_LEAD:
		s.pursued_leads.append(id)
	elif action.kind == Kind.SUBMIT and not result.refused:
		s.submissions[id] = uncertainty
	return {
		"committed": true, "refused": result.refused, "outcome": result.explanation,
		"cause": result.cause, "changes": result.changes.duplicate(),
		"unresolved_leads": offers[id].unresolved_leads, "funds_spent": option.expense,
	}
