## Finding — Driver activity is definition-dependent

There is no single correct definition of an "active driver." Depending on how far back you look, the count of active drivers changes materially. We calculated activity across four windows — 3, 6, 9, and 12 months where drivers must have completed at least 3 trips — all measured backward from the most recent trip date in the dataset (not today's real-world date, since the trip data only covers 2024).

| Window | Active drivers |
|---|---|
| Last 3 months  | 3515 |
| Last 6 months  | 3988 |
| Last 9 months  | 4000 |
| Last 12 months | 4000 |

**Recommendation:** rather than picking one definition, the drivers_table intermediate exposes all four as separate columns (`trip_active_last_3_months`, `_6_months`, `_9_months`, `_12_months`), so Growth, Finance, and Driver Ops can each read the window that matches how they think about activity, instead of the model silently picking a winner. 

160 of the duplicate driver rows have zero trips attached — meaning for these drivers, one of the two tenures is genuinely empty (likely a re-onboarding that hasn't driven yet, or a dead record), while the other tenure holds all real trip history. This confirms the edge case called out above is not rare: a purely date-based tiebreaker (order by onboarded_at desc) would have kept the empty row and discarded the real one for all 160 of these drivers, silently orphaning their trip history. Resolving by trip-count instead of date was necessary, not just a defensive extra step.

