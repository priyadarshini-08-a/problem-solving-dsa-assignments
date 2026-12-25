from collections import deque
import re


class HubNode:
    def __init__(self, code):
        self.code = code
        self.left = None
        self.right = None


class HubBST:
    def __init__(self):
        self.root = None

    def insert(self, code):
        def _ins(n, val):
            if not n:
                return HubNode(val)
            if val < n.code:
                n.left = _ins(n.left, val)
            elif val > n.code:
                n.right = _ins(n.right, val)
            return n

        self.root = _ins(self.root, code)

    def search(self, code):
        cur = self.root
        while cur:
            if code == cur.code:
                return True
            cur = cur.left if code < cur.code else cur.right
        return False

    def height(self):
        def _h(n):
            if not n:
                return 0
            return 1 + max(_h(n.left), _h(n.right))

        return _h(self.root)


def check_duplicate_hub_scans(scans):
    seen_hubs = {}
    alerts = []
    for tracking_id, hub in scans:
        key = (tracking_id, hub)
        if key in seen_hubs:
            seen_hubs[key] += 1
            alerts.append((tracking_id, hub, seen_hubs[key]))
        else:
            seen_hubs[key] = 1
    return alerts


def bfs_fewest_hops(graph, start, goal):
    q = deque([(start, [start])])
    visited = {start}
    while q:
        node, path = q.popleft()
        if node == goal:
            return path
        for nxt in graph.get(node, []):
            if nxt not in visited:
                visited.add(nxt)
                q.append((nxt, path + [nxt]))
    return None


def dfs_reachable(graph, depot):
    visited = set()
    order = []

    def _dfs(u):
        visited.add(u)
        order.append(u)
        for v in graph.get(u, []):
            if v not in visited:
                _dfs(v)

    _dfs(depot)
    return order


def best_4h_average(hourly_counts):
    k = 4
    window_sum = sum(hourly_counts[:k])
    best_sum = window_sum
    best_start = 0
    for i in range(k, len(hourly_counts)):
        window_sum += hourly_counts[i] - hourly_counts[i - k]
        if window_sum > best_sum:
            best_sum = window_sum
            best_start = i - k + 1
    return best_start, best_start + k - 1, best_sum / k


def is_route_palindrome(route_desc):
    tokens = [t.upper() for t in re.split(r"[^A-Za-z0-9]+", route_desc) if t]
    l, r = 0, len(tokens) - 1
    while l < r:
        if tokens[l] != tokens[r]:
            return False
        l += 1
        r -= 1
    return True


def main():
    bst_rand = HubBST()
    for code in ["MAA", "BLR", "DEL", "HYD", "BOM", "CCU", "COK", "PNQ", "NAG", "GOI"]:
        bst_rand.insert(code)
    bst_sorted = HubBST()
    for code in sorted(["MAA", "BLR", "DEL", "HYD", "BOM", "CCU", "COK", "PNQ", "NAG", "GOI"]):
        bst_sorted.insert(code)
    print(f"[Set 3 - T1] BST height random={bst_rand.height()} vs sorted={bst_sorted.height()}, search BLR={bst_rand.search('BLR')}")

    scans = [("TRK1", "BLR"), ("TRK2", "MAA"), ("TRK1", "BLR"), ("TRK1", "HYD")]
    print("[Set 3 - T2] Repeat scans at same hub:", check_duplicate_hub_scans(scans))

    hubs = {
        "BLR": ["MAA", "HYD", "BOM"],
        "MAA": ["BLR", "HYD", "COK"],
        "HYD": ["BLR", "MAA", "NAG"],
        "BOM": ["BLR", "PNQ", "DEL"],
        "PNQ": ["BOM", "DEL"],
        "DEL": ["BOM", "PNQ", "CCU"],
        "CCU": ["DEL", "NAG"],
        "NAG": ["HYD", "CCU"],
        "COK": ["MAA", "BLR"],
        "GOI": ["BOM"],
    }
    print("[Set 3 - T3] Fewest hops BLR->CCU:", bfs_fewest_hops(hubs, "BLR", "CCU"))
    print("[Set 3 - T3] DFS reachable from BLR:", dfs_reachable(hubs, "BLR"))

    hourly = [120, 340, 510, 490, 620, 410, 290, 380, 560, 610, 450, 300]
    s, e, avg = best_4h_average(hourly)
    print(f"[Set 3 - T4] Best 4h window hours {s}-{e}, avg={avg:.2f}")

    print("[Set 3 - T5] Palindrome checks:", is_route_palindrome("BLR -> MAA -> HYD -> MAA -> blr"), is_route_palindrome("BLR - DEL - MAA"))


if __name__ == "__main__":
    main()