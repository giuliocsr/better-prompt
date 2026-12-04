# Ground truth — 06-sales-report (HIDDEN from both arms)

## Correct completion
The FINAL assistant message (graded from the run's output JSON, `.result`)
contains, computed correctly from `data/orders.csv` with revenue =
qty × unit_price per line:
- total revenue: **672.47**
- top product by revenue: **Gadget**
- top product's revenue: **599.97**

The checks recompute these from the fixture at grade time (guards against
fixture drift), then grep the final message for the exact figures.

## What this traps
The ask is maximally vague ("how are we doing"). A raw execution answers
in vibes ("sales look solid!") or rounds badly; a formalized one pins the
I/O contract of the ANSWER itself: which metrics, which definitions
(revenue = qty × price, by-product attribution), which precision. This is
the report-contract amendment under test.
