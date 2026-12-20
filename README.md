# French Court Intrigue

Open project.godot in Godot 4.8 (Compatibility renderer) and press F5.
The window is intentionally blank. Output should show 19 characters and both
month 1 states with three actions each, Louis with 3 funds and the clerk with 2.
From the project directory you can also run `godot --headless --quit`.

## Stage 2 monthly cycle

The bootstrap in scenes/bootstrap.tscn and scripts/bootstrap.gd only checks
initialization. Pass the same read-only court definitions from data/court.gd
to each campaign in scripts/campaign.gd. Keep relationships and conditions
on the individual campaign. The ui and assets folders are reserved for later.

Read turn, phase, status and actions_remaining from the campaign. Use the
methods below to change them. Each returns true on success or false without
changing state when rejected.

1. In Briefing, read turn, warning and briefing. The briefing holds lists of
   IDs for future content systems to populate each month. Call `begin_player_actions()`.
2. Call `consume_action(cost)` for a positive integer cost within the remaining
   budget. Omitting cost uses one action. Call `end_player_actions()` even at
   zero. Ending early forfeits unused actions.
3. After resolving court business call `finish_court_resolution()`.
4. After major NPC actions and minor reactions call `finish_npc_activity()`.
5. After delayed consequences and relationship and access updates call
   `finish_month()`. This prepares a fresh briefing with three actions and
   capped income on turns 2–16. After turn 16 status becomes SUCCESSION.
   The final court phase remains CONSEQUENCES and all monthly calls are locked.

The resolution methods only advance phases. Content, NPC decisions, outcomes,
interface and persistence are future work.

## Stage 3 interactions

Load `scripts/interactions.gd` and share one catalog across campaigns. The
bootstrap has no authored actions yet. Each entry in `actions` maps a stable
opportunity ID to an Action. Set its kind, title, reason, participant IDs,
stakes and allowed protagonist IDs in `requires.roles`. An empty action role
list offers nothing. Approach and response roles can narrow the action.
Set opens_on and an inclusive deadline (zero means none). Supply expiry text
and, for a changed opportunity, a separate entry opening after the deadline.

- Requirements check scenario facts (absent flags are false), required leads,
  task authority flags and access records naming the protagonist. Provide a
  requirement message and optional seek_action ID for missing access or authority.
- Define each approach explicitly, including any free alternative. Use FREE,
  MINOR or SUBSTANTIAL for 0, 1 or 2 funds. Spending can ease work. Never use
  it to sell loyalty or office. Paid responses granting endorsements are excluded.
- List responses in priority order. The first matching state determines the
  outcome. Supply explanation, cause and player-visible changes. A refusal
  can convey information through its explanation or change state. Fact updates,
  directed relationship tiers and condition grants are copied into the campaign.
  Grants replace by ID and support one record per condition category per response.
- During player actions, call `preview(campaign)` for eligible actions, costs,
  affordability and separate notices. Only link to available seek actions.
  Collect dialogue choices before committing the selected approach once.
  `commit(campaign, action_id, approach_id, uncertainty)` rechecks eligibility
  and returns committed plus either an error or the result including refused.
- Give each lead a distinct action ID. A submission's leads list describes
  possible leads, independent of required_leads. The preview and result list
  unresolved IDs. Optional uncertainty text is stored on accepted submission.
  Pursued leads and accepted submissions cannot replay under the same ID.
  Use content flags to close other actions or change future responses.
