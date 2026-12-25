from collections import deque
import random
import time


class BSTNode:
    def __init__(self, key):
        self.key = key
        self.left = None
        self.right = None


class CategoryBST:
    def __init__(self):
        self.root = None

    def insert(self, key):
        def _insert(node, val):
            if not node:
                return BSTNode(val)
            if val < node.key:
                node.left = _insert(node.left, val)
            elif val > node.key:
                node.right = _insert(node.right, val)
            return node

        self.root = _insert(self.root, key)

    def search(self, key):
        cur = self.root
        while cur:
            if key == cur.key:
                return True
            cur = cur.left if key < cur.key else cur.right
        return False

    def inorder(self):
        out = []

        def _dfs(n):
            if n:
                _dfs(n.left)
                out.append(n.key)
                _dfs(n.right)

        _dfs(self.root)
        return out

    def preorder(self):
        out = []

        def _dfs(n):
            if n:
                out.append(n.key)
                _dfs(n.left)
                _dfs(n.right)

        _dfs(self.root)
        return out

    def postorder(self):
        out = []

        def _dfs(n):
            if n:
                _dfs(n.left)
                _dfs(n.right)
                out.append(n.key)

        _dfs(self.root)
        return out


class ChainedHashTable:
    def __init__(self, capacity=16):
        self.capacity = capacity
        self.buckets = [[] for _ in range(capacity)]
        self.collisions = 0

    def _hash(self, key):
        return sum((i + 1) * ord(ch) for i, ch in enumerate(key)) % self.capacity

    def put(self, key, value):
        idx = self._hash(key)
        bucket = self.buckets[idx]
        for pair in bucket:
            if pair[0] == key:
                pair[1] = value
                return
        if bucket:
            self.collisions += 1
        bucket.append([key, value])

    def get(self, key):
        idx = self._hash(key)
        for k, v in self.buckets[idx]:
            if k == key:
                return v
        return None


def deploy_order_and_cycle_check(edges):
    adj = {u: [] for u, _ in edges} | {v: [] for _, v in edges}
    indegree = {node: 0 for node in adj}
    for src, dst in edges:
        adj[src].append(dst)
        indegree[dst] += 1

    # Kahn's BFS topological sort
    q = deque([n for n, d in indegree.items() if d == 0])
    topo = []
    while q:
        u = q.popleft()
        topo.append(u)
        for v in adj[u]:
            indegree[v] -= 1
            if indegree[v] == 0:
                q.append(v)

    has_cycle = len(topo) != len(adj)
    return topo, has_cycle


def busiest_3h_window(rpm_1440):
    window = 180  # 3 hours in minutes
    curr = sum(rpm_1440[:window])
    best_sum = curr
    best_start = 0
    for i in range(window, len(rpm_1440)):
        curr += rpm_1440[i] - rpm_1440[i - window]
        if curr > best_sum:
            best_sum = curr
            best_start = i - window + 1
    return best_start, best_start + window - 1, best_sum


def gift_card_pairs(sorted_amounts, target):
    left, right = 0, len(sorted_amounts) - 1
    pairs = []
    while left < right:
        s = sorted_amounts[left] + sorted_amounts[right]
        if s == target:
            pairs.append((sorted_amounts[left], sorted_amounts[right]))
            left += 1
            right -= 1
        elif s < target:
            left += 1
        else:
            right -= 1
    return pairs


def main():
    categories = [
        "Electronics", "Books", "Fashion", "Home", "Toys",
        "Sports", "Beauty", "Grocery", "Auto", "Garden",
        "Music", "Pets", "Health", "Office", "Jewelry",
    ]
    bst = CategoryBST()
    for c in categories:
        bst.insert(c)
    print("[Set 1 - T1] Search 'Books':", bst.search("Books"), "| Inorder[:5]:", bst.inorder()[:5])
    print("[Set 1 - T1] Preorder[:5]:", bst.preorder()[:5], "| Postorder[:5]:", bst.postorder()[:5])

    ht = ChainedHashTable(capacity=8)
    for k in ["SKU-A", "SKU-B", "SKU-C", "SKU-D", "SKU-E", "SKU-F", "SKU-G", "SKU-H", "SKU-I", "SKU-J"]:
        ht.put(k, f"item_{k}")
    print(f"[Set 1 - T2] Chained HT collisions on 10 SKUs (cap=8): {ht.collisions}")

    skus = [f"SKU-{i:06d}" for i in range(100_000)]
    built_in = {s: i for i, s in enumerate(skus)}
    rng = random.Random(42)
    queries = [rng.choice(skus) for _ in range(10_000)]

    t0 = time.perf_counter()
    for q in queries:
        _ = built_in.get(q)
    t_dict = (time.perf_counter() - t0) * 1000

    ht_100k = ChainedHashTable(capacity=131_072)
    for s in skus:
        ht_100k.put(s, 1)
    t0 = time.perf_counter()
    for q in queries:
        _ = ht_100k.get(q)
    t_custom = (time.perf_counter() - t0) * 1000
    print(f"[Set 1 - T2] 10k lookups (100k SKUs): dict={t_dict:.3f} ms vs custom_chained={t_custom:.3f} ms")

    valid_edges = [("cart", "pricing"), ("pricing", "inventory"), ("frontend", "cart"), ("inventory", "warehouse")]
    order, cycle = deploy_order_and_cycle_check(valid_edges)
    _, cycle_found = deploy_order_and_cycle_check(valid_edges + [("warehouse", "cart")])
    print(f"[Set 1 - T3] Deploy order={order}, cycle={cycle} | With back-edge cycle={cycle_found}")

    rpm = [rng.randint(200, 1500) for _ in range(1440)]
    start, end, total = busiest_3h_window(rpm)
    print(f"[Set 1 - T4] Busiest 3h window: min {start}-{end}, total requests={total}")

    orders_sorted = [150, 250, 400, 550, 750, 850, 1000]
    print("[Set 1 - T5] Gift card pairs for 1000:", gift_card_pairs(orders_sorted, 1000))


if __name__ == "__main__":
    main()