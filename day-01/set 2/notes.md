# Set 2 – Retail Banking Transaction Review

| Task / Algorithm | Best | Average | Worst | Space | Rationale |
| :--- | :--- | :--- | :--- | :--- | :--- |
| Binary Search (100k) | O(1) | O(log n) | O(log n) | O(1) | ~17 max comparisons vs 100k linear |
| Insertion Sort | O(n) | O(n^2) | O(n^2) | O(1) | Stable; fast on nearly sorted statements |
| Merge Sort | O(n log n) | O(n log n) | O(n log n) | O(n) | Stable; preserves tie order |
| Hash Map + 60s Check | O(1) | O(n) | O(n) | O(n) | Fast lookup on (account, amount, merchant) |
| Queue / Stack | O(1) | O(1) | O(1) | O(n) | Exact FIFO review line & LIFO undo |
| Divide & Conquer Min/Max | O(n) | O(n) | O(n) | O(log n) | Recursive split; compare against linear scan |

Stability matters when two postings share a timestamp (e.g., authorization stays before capture). See `output.txt` for sample run output.