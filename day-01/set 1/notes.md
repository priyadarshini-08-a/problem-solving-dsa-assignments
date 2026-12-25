# Set 1 – Retail Order Desk: Complexity & Rationale

## Paper Trace (Task 2 – Sample Amounts: [250, 120, 400, 120, 90], Descending)
- Pass 1 (120 vs 250): [250, 120, 400, 120, 90]
- Pass 2 (400 shifts left): [400, 250, 120, 120, 90]
- Pass 3 (120 stays): [400, 250, 120, 120, 90]
- Merge sort (top-down): splits into [250, 120, 400] and [120, 90], merges sub-runs in descending order.

## Greedy Failure Example (Task 5)
- Coins: [1, 3, 4], Refund: 6
- Greedy picks 4 + 1 + 1 (3 coins).
- DP picks 3 + 3 (2 coins).

## Complexity & Data-Structure Rationale
- T1 Search: Linear O(n) scans up to 50,000 rows; Binary O(log n) takes ~16 comparisons on sorted IDs.
- T2 Sort: Insertion O(n^2) is slow on large inputs; Merge Sort O(n log n) guarantees bounds; Python Timsort is fastest in practice.
- T3 Duplicates: Hash map keyed by (customerId, amount, YYYY-MM-DD HH:MM) gives O(n) average time and O(n) space.
- T4 Stack/Queue: Custom list-backed queue compacts with a front pointer; collections.deque is safer in production.
- T5 Change: Greedy O(k log k) can fail; DP O(n*k) time / O(n) space guarantees minimum notes/coins.