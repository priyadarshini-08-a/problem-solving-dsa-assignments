# Set 3 – Logistics Network and Delivery Windows: Network & Choices

## Adjacency List (10 Hubs)
- `BLR`: `MAA`, `HYD`, `BOM`
- `MAA`: `BLR`, `HYD`, `COK`
- `HYD`: `BLR`, `MAA`, `NAG`
- `BOM`: `BLR`, `PNQ`, `DEL`
- `PNQ`: `BOM`, `DEL`
- `DEL`: `BOM`, `PNQ`, `CCU`
- `CCU`: `DEL`, `NAG`
- `NAG`: `HYD`, `CCU`
- `COK`: `MAA`, `BLR`
- `GOI`: `BOM`

## Algorithm Choices
- **Hub BST (Task 1):** Stores hub codes for ordered lookup. Sorted insertion degenerates the tree into a skewed chain (height $n$ instead of $\approx \log_2 n$), turning searches into $O(n)$.
- **Hash Map Scan Check (Task 2):** Keying by `(tracking_id, hub)` detects repeat scans at the same hub in $O(1)$ average time.
- **BFS & DFS Routing (Task 3):** BFS finds the fewest-hop route in unweighted graphs; DFS lists all hubs reachable from the central depot.
- **4-Hour Sliding Window (Task 4):** A running 4-hour sum computes the highest average in $O(n)$ time.
- **Two-Pointer Palindrome Check (Task 5):** Tokenizes hub codes (ignoring case and separators) and compares ends in $O(n)$ time with $O(1)$ comparison space.