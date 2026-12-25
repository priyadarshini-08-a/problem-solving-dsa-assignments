# Set 3 – Selection Sort Trace (urgency, arrival_min)

Input: [(2, 540), (1, 600), (2, 510), (3, 480)] (1 = highest urgency)

- Pass 1: min (1, 600) swaps with index 0 -> [(1, 600), (2, 540), (2, 510), (3, 480)]
- Pass 2: min (2, 510) swaps with index 1 -> [(1, 600), (2, 510), (2, 540), (3, 480)]
- Pass 3: (2, 540) already in place -> [(1, 600), (2, 510), (2, 540), (3, 480)]

# Set 3 – Hospital Appointment Desk: Complexity & Choices

- T1 Search: Binary search over 20,000 patients makes 1,000 lookups dramatically faster than linear scan.
- T2 Sorting: Selection sort is O(n^2) and unstable; Quick sort averages O(n log n) with lower runtime at scale.
- T3 Double-Booking: A set of (patient_id, slot) gives O(1) checks; list scans degrade to O(n^2) at peak load.
- T4 Queue/Stack: Custom FIFO queue models walk-in tokens; custom LIFO stack models recently viewed charts.
- T5 Scheduling: DP finds max non-overlapping appointments (O(n^2) here, O(n log n) with binary search); shortest-duration greedy fails on overlapping slots.
