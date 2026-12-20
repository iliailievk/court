# French Court Intrigue

Stage 1 establishes the shared 2D campaign model. Open project.godot in Godot 4.7.2 and run the main scene, or run `godot --headless --quit` here. The bootstrap prints the cast count and both starting states to Output. The window is intentionally blank.

- `data/court.gd` holds one shared roster. Treat its character definitions as read-only. Display labels may change independently of IDs.
- `scripts/campaign.gd` owns per-route state. Pass the same court to both constructors. Only the player ID changes which protagonist is controlled. An absent relationship has no starting tier.
- `scenes/bootstrap.tscn` and `scripts/bootstrap.gd` exercise initialization. The ui and assets directories are reserved for later work.

The future turn resolver owns phase progression. Call finish_month() after applying consequences. It opens the next briefing with capped income or enters succession after month 16. Turn and phase describe the last court month once succession begins. No succession outcome is inferred.

Action definitions, NPC decisions, scenario content, starting relationship assignments, appointment and succession calculations, UI and persistence remain future work.
