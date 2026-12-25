from collections import deque
import re


class ClaimNode:
    def __init__(self, claim_id):
        self.claim_id = claim_id
        self.left = None
        self.right = None


class ClaimBST:
    def __init__(self):
        self.root = None

    def insert(self, claim_id):
        def _ins(node, val):
            if not node:
                return ClaimNode(val)
            if val < node.claim_id:
                node.left = _ins(node.left, val)
            elif val > node.claim_id:
                node.right = _ins(node.right, val)
            return node

        self.root = _ins(self.root, claim_id)

    def search(self, claim_id):
        cur = self.root
        while cur:
            if claim_id == cur.claim_id:
                return True
            cur = cur.left if claim_id < cur.claim_id else cur.right
        return False

    def inorder(self):
        res = []

        def _go(n):
            if n:
                _go(n.left)
                res.append(n.claim_id)
                _go(n.right)

        _go(self.root)
        return res

    def preorder(self):
        res = []

        def _go(n):
            if n:
                res.append(n.claim_id)
                _go(n.left)
                _go(n.right)

        _go(self.root)
        return res

    def postorder(self):
        res = []

        def _go(n):
            if n:
                _go(n.left)
                _go(n.right)
                res.append(n.claim_id)

        _go(self.root)
        return res


def normalize_claim_key(policy_no, incident_date):
    clean_policy = re.sub(r"\s+", "", policy_no).upper()
    clean_date = re.sub(r"\s+", "", incident_date).upper()
    return (clean_policy, clean_date)


def detect_duplicate_claims(claims):
    seen = {}
    duplicates = []
    for cid, policy, date in claims:
        key = normalize_claim_key(policy, date)
        if key in seen:
            duplicates.append((seen[key], cid, key))
        else:
            seen[key] = cid
    return duplicates


def shortest_stage_path(graph, start, goal):
    if start not in graph or goal not in graph:
        return None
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


def has_stage_cycle(graph):
    state = {}  # 0=unvisited, 1=visiting, 2=done

    def _dfs(u):
        state[u] = 1
        for v in graph.get(u, []):
            st = state.get(v, 0)
            if st == 1:
                return True
            if st == 0 and _dfs(v):
                return True
        state[u] = 2
        return False

    return any(state.get(n, 0) == 0 and _dfs(n) for n in graph)


def longest_spike_run(daily_counts, threshold=100):
    best = cur = 0
    for c in daily_counts:
        if c > threshold:
            cur += 1
            best = max(best, cur)
        else:
            cur = 0
    return best


def merge_sorted_claims(list_a, list_b):
    i = j = 0
    merged = []
    while i < len(list_a) and j < len(list_b):
        if list_a[i] <= list_b[j]:
            merged.append(list_a[i])
            i += 1
        else:
            merged.append(list_b[j])
            j += 1
    merged.extend(list_a[i:])
    merged.extend(list_b[j:])
    return merged


def main():
    bst = ClaimBST()
    for cid in [500, 300, 700, 200, 400, 600, 800]:
        bst.insert(cid)
    print("[Set 2 - T1] Inorder (sorted):", bst.inorder())
    print("[Set 2 - T1] Preorder:", bst.preorder(), "| Postorder:", bst.postorder())
    print("[Set 2 - T1] Search 400/999:", bst.search(400), bst.search(999))

    claims = [
        ("C1", "pol-101", "2026-10-12"),
        ("C2", " POL 101 ", "2026-10-12"),
        ("C3", "POL-102", "2026-10-12"),
    ]
    print("[Set 2 - T2] Duplicates:", detect_duplicate_claims(claims))
    print("[Set 2 - T2] Empty claims test:", detect_duplicate_claims([]))

    stages = {
        "registration": ["assessment"],
        "assessment": ["surveyor", "settlement"],
        "surveyor": ["settlement"],
        "settlement": [],
    }
    print("[Set 2 - T3] Shortest path:", shortest_stage_path(stages, "registration", "settlement"))
    stages_loop = {k: list(v) for k, v in stages.items()}
    stages_loop["settlement"].append("assessment")
    print("[Set 2 - T3] Cycle normal/loop:", has_stage_cycle(stages), has_stage_cycle(stages_loop))

    print("[Set 2 - T4] Spike runs:", longest_spike_run([80, 120, 150, 105, 90, 200, 110]), longest_spike_run([]))
    print("[Set 2 - T5] Merged:", merge_sorted_claims([101, 105, 110], [102, 105, 120]))
    print("[Set 2 - T5] Empty merge:", merge_sorted_claims([], [102, 105]))


if __name__ == "__main__":
    main()