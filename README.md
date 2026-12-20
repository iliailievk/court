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
