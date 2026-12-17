# Day 4 – Doing Scrum: Sprint Simulation

This repository folder contains the Day 4 Sprint Simulation artifacts across three business scenarios: **Digital Wallet Application** (mid-sprint change & Jira sprint execution), **Airline Web Check-in** (blocked dependency & async distributed stand-up), and **E-Learning Application** (late-sprint scope change & velocity calculation).

## Full Deliverable Document
📄 [View Full Report, Jira Screenshots & Burndown Chart (Day 4.pdf)](./Day%204.pdf)

*(Note: Change `Day%204.pdf` above to `Day%204.docx` if you uploaded a Word file instead of a PDF.)*

---

## Set 1 – Digital Wallet Application (Mid-Sprint Change)
* **Scenario:** A 5-developer fintech team in a 10-day Sprint (previous velocities: `21, 24, 23` → **22.67 pts average**) handles an urgent Day 4 **Refund-to-Wallet (5 pts)** request.
* **Sprint Goal:** Deliver a working core wallet flow allowing users to link a bank account, add money via UPI, send money to friends, and view receipts with zero payment errors.
* **Key Artifacts Included:**
  * **Sprint Backlog & Scope Swap:** Committed **22 points** (`US-01` to `US-06`), broken into hourly sub-tasks on Jira, then swapped `-4 pts` (`US-05`, `US-06`) for `+5 pts` (`US-07` Refund-to-Wallet) to maintain **23 points** within capacity.
  * **Day 3 Stand-up & Impediment Log:** Tracked and resolved sandbox API key, UI copy, and staging database blockers (`IMP-01` to `IMP-03`).
  * **10-Day Burndown & Retrospective:** Completed all **23 points** by Day 10; mapped Definition of Done (DoD) to a 4-stage CI/CD pipeline (`Build → Test → Review → Merge`).

---

## Set 2 – Airline Web Check-in (Blocked Dependency)
* **Scenario:** A 6-member airline check-in team in an 8-day Sprint (70% focus factor → **33.6 focus person-days**, **27 committed points**) handles a mid-sprint payment-gateway sandbox outage.
* **Key Artifacts Included:**
  * **Sprint Plan & DoR Check:** Verified INVEST, acceptance criteria, and dependencies across `WC-01` to `WC-06`.
  * **Impediment Log (`IMP-01`):** Unblocked `WC-03` (Paid Seat Upgrade) within 4 hours using a WireMock payment stub while escalating through vendor support levels.
  * **Backlog Refinement:** Split oversized 13-point ancillary story (`WC-08`) into `WC-08a` Extra Baggage (5 pts), `WC-08b` Meals (3 pts), and `WC-08c` Lounge/Insurance (5 pts).
  * **Sprint Review & Async Stand-up:** 60-minute demo script against Given/When/Then criteria and a written async stand-up across **IST** and **GMT** time zones.

---

## Set 3 – E-Learning Application (Late-Sprint Scope Change)
* **Scenario:** An e-learning team on Day 6 of a 10-day Sprint (**30-point velocity**) evaluates a late **Certificate Download (5 pts)** launch request.
* **Key Artifacts Included:**
  * **Change-Impact Analysis:** Swapped out unstarted `EL-04` (Video Bookmarks – 5 pts) for `EL-06` (Certificate Download – 5 pts) to keep Sprint scope capped at **30 points**.
  * **Velocity Calculation:** Earned **26 points** (`EL-05` at 80% done counted as **0 points** under Scrum's zero-partial-credit rule).
  * **Start-Stop-Continue Retrospective & DevOps Note:** 3 SMART action items and an overview of how linting, unit tests, and CI/CD pipelines enforce the DoD.
