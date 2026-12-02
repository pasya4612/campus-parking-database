# Verification

The reconstructed schema, triggers, seed data, five original query scenarios plus the occupancy KPI, and all ten regression checks executed successfully on a newly initialized, isolated MariaDB 10.4.32 instance. It was shut down after the run.

Key observed results from the synthetic data:

| Zone | Total slots | Available | Occupied | Occupancy |
| --- | ---: | ---: | ---: | ---: |
| Zona A | 3 | 2 | 1 | 33.33% |
| Zona B | 2 | 0 | 2 | 100% |
| Zona C | 1 | 0 | 1 | 100% |

One completed 9-hour 15-minute motorcycle session was billed as 10 hours at Rp2,000/hour, totaling Rp20,000. Regression checks confirmed:

- Rounded duration and fee.
- Capacity reservation and restoration.
- Rejection of incompatible vehicle types, full zones, and duplicate active entries.
- Rejected transactions do not consume a slot.
- Minimum one-hour charge and historical entry rate.
- Further edits to a closed transaction do not restore another slot.

These are reproducible demonstration results, not measurements of real campus usage.
