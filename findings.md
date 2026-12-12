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

There is no single correct answer to "how many active riders does Cobalt have." Measuring activity across four trailing windows (3, 6, 9, 12 months, anchored to the latest date in the trip data, not today's real-world date) produces four very different totals:

Window	Active riders
Last 3 months	12,725
Last 6 months	17,391
Last 9 months	19,022
Last 12 months	19,662

Going from a 3-month window to a 12-month window nearly doubles the active rider count (+54.5%, 12,725 → 19,662). This is a separate axis of disagreement from the CRM-flag-vs-completed-trip definitional question raised in the brief — even holding the definition of "active" constant (e.g., "requested a trip"), the time window alone swings the number by more than 50%.

Why this happens: the 3-month window only captures riders who used the platform very recently. Many riders who were genuinely regular customers earlier in the year, but happened not to ride in the final quarter, drop out of the 3-month count entirely — even though they rode consistently for most of the year.

Recommendation: the rider mart should expose activity across multiple windows (3/6/9/12 months) as separate columns, the same way it exposes multiple activity definitions (CRM flag / requested / completed / completed non-fraud). Neither the window nor the definition alone is "correct" — Growth, Finance, and Ops should each be able to read the combination of window and definition that matches how they think about engagement, rather than being handed one blended number.

Assumption logged: all windows are calculated backward from max(accepted_at) in RAW_TRIPS, not from the real-world current date, since the trip data represents a fixed historical snapshot (2024) rather than a live, continuously updating feed.