# Set 1 – E-Commerce Catalogue and Traffic Analysis: Decision Table

| Problem | Data Structure / Pattern | Why This Choice |
| :--- | :--- | :--- |
| Category browsing & search (15 categories) | Binary Search Tree (BST) | Supports ordered insert and lookup; inorder traversal yields alphabetical categories. |
| SKU look-up & collision demo (100,000 SKUs) | Hash Table with Chaining vs. Built-in `dict` | Provides $O(1)$ average look-up; chaining keeps colliding keys in buckets instead of overwriting, while Python's C-backed `dict` wins on raw throughput. |
| Microservice deployment order & cycle check | Directed Graph + Kahn's BFS / DFS | Respects dependency edges during topological ordering; an incomplete ordering flags circular dependencies. |
| Busiest 3-hour window (1,440 minutes) | Fixed-Size Sliding Window | Maintains the rolling 180-minute sum in $O(n)$ time and $O(1)$ extra space instead of recomputing slices. |
| Gift-card pair sum | Two Pointers on Sorted Array | Scans inward from both ends in $O(n)$ time without $O(n^2)$ nested loops. |