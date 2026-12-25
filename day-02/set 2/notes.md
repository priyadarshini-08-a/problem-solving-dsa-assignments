# Set 2 – Insurance Claims Processing: Complexity Table

| Task | Time Complexity | Space Complexity | Edge Case Notes |
| :--- | :--- | :--- | :--- |
| Claim BST (insert, search, traversals) | $O(h)$ search/insert; $O(n)$ traversal | $O(n)$ | **Inorder** traversal returns claim IDs in sorted order; sorted insertions degrade height $h$ toward $n$. |
| Near-duplicate claim detection (hashing) | $O(n)$ average | $O(n)$ | Normalizes letter case and whitespace before hashing; returns `[]` on empty input. |
| Approval stages (BFS shortest path, DFS cycle) | $O(V + E)$ | $O(V)$ | 3-state DFS detects back-edges/loops; missing start/goal nodes return `None`. |
| Longest claim-spike run (> 100/day) | $O(n)$ | $O(1)$ | Returns `0` on empty input; strict `>` excludes exact `100`-claim days. |
| Two-pointer sorted claim merge | $O(n + m)$ | $O(n + m)$ | Handles empty lists and preserves duplicate claim IDs without extra sorting. |