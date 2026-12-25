import random
import time
from bisect import bisect_left


# Task 1: Binary vs Linear Search with comparison counts
def binary_search_count(arr, target):
    lo, hi = 0, len(arr) - 1
    comps = 0
    while lo <= hi:
        mid = (lo + hi) // 2
        comps += 1
        if arr[mid] == target:
            return mid, comps
        if arr[mid] < target:
            lo = mid + 1
        else:
            hi = mid - 1
    return -1, comps


def linear_search_count(arr, target):
    comps = 0
    for i, v in enumerate(arr):
        comps += 1
        if v == target:
            return i, comps
    return -1, comps


# Task 2: Stable Insertion Sort & Merge Sort by posting date
def insertion_sort_tx(txs):
    arr = list(txs)
    for i in range(1, len(arr)):
        key = arr[i]
        j = i - 1
        while j >= 0 and arr[j]["posted_at"] > key["posted_at"]:
            arr[j + 1] = arr[j]
            j -= 1
        arr[j + 1] = key
    return arr


def merge_sort_tx(txs):
    if len(txs) <= 1:
        return list(txs)
    mid = len(txs) // 2
    left = merge_sort_tx(txs[:mid])
    right = merge_sort_tx(txs[mid:])
    out = []
    i = j = 0
    while i < len(left) and j < len(right):
        if left[i]["posted_at"] <= right[j]["posted_at"]:
            out.append(left[i])
            i += 1
        else:
            out.append(right[j])
            j += 1
    out.extend(left[i:])
    out.extend(right[j:])
    return out


# Task 3: Duplicate postings within 60 seconds (same account, amount, merchant)
def detect_duplicate_postings(txs, window_sec=60):
    buckets = {}
    alerts = []
    for tx in sorted(txs, key=lambda x: x["posted_at"]):
        key = (tx["account"], tx["amount"], tx["merchant"])
        prev_ts = buckets.get(key)
        if prev_ts is not None and (tx["posted_at"] - prev_ts) <= window_sec:
            alerts.append((key, prev_ts, tx["posted_at"], tx["tx_id"]))
        buckets[key] = tx["posted_at"]
    return alerts


# Task 4: Queue & Stack from scratch (no library collections)
class ArrayQueue:
    def __init__(self):
        self.items = []
        self.front = 0

    def enqueue(self, x):
        self.items.append(x)

    def dequeue(self):
        if self.front >= len(self.items):
            return None
        val = self.items[self.front]
        self.front += 1
        return val


class ArrayStack:
    def __init__(self):
        self.items = []

    def push(self, x):
        self.items.append(x)

    def pop(self):
        return self.items.pop() if self.items else None


# Task 5: Divide-and-Conquer Min/Max vs Brute Force
def minmax_dnc(arr, lo, hi):
    if lo == hi:
        return arr[lo], arr[lo]
    if hi == lo + 1:
        return (arr[lo], arr[hi]) if arr[lo] <= arr[hi] else (arr[hi], arr[lo])
    mid = (lo + hi) // 2
    l_min, l_max = minmax_dnc(arr, lo, mid)
    r_min, r_max = minmax_dnc(arr, mid + 1, hi)
    return min(l_min, r_min), max(l_max, r_max)


def minmax_brute(arr):
    mn = mx = arr[0]
    for x in arr[1:]:
        if x < mn:
            mn = x
        if x > mx:
            mx = x
    return mn, mx


def main():
    tx_ids = list(range(1, 100_001))
    _, b_best = binary_search_count(tx_ids, 50_000)
    _, b_worst = binary_search_count(tx_ids, 99_999)
    rng = random.Random(42)
    avg_b = sum(binary_search_count(tx_ids, rng.randint(1, 100_000))[1] for _ in range(500)) / 500
    _, l_worst = linear_search_count(tx_ids, 100_000)
    print(f"[Set 2 - T1] Binary comps best={b_best}, avg={avg_b:.1f}, worst={b_worst} | Linear worst={l_worst}")

    stmt = [
        {"tx_id": "T1", "posted_at": 100, "desc": "auth"},
        {"tx_id": "T2", "posted_at": 100, "desc": "capture"},
        {"tx_id": "T3", "posted_at": 90, "desc": "fee"},
    ]
    s_merge = merge_sort_tx(stmt)
    print("[Set 2 - T2] Stable order (T1 before T2):", [(x["tx_id"], x["posted_at"]) for x in s_merge])

    txs = [
        {"tx_id": "A1", "account": "ACC1", "amount": 500.0, "merchant": "M1", "posted_at": 1000},
        {"tx_id": "A2", "account": "ACC1", "amount": 500.0, "merchant": "M1", "posted_at": 1045},
        {"tx_id": "A3", "account": "ACC1", "amount": 500.0, "merchant": "M1", "posted_at": 1200},
    ]
    print("[Set 2 - T3] Duplicate alerts:", detect_duplicate_postings(txs))

    q = ArrayQueue()
    q.enqueue("REV-1")
    q.enqueue("REV-2")
    st = ArrayStack()
    st.push("ADJ-1")
    st.push("ADJ-2")
    print(f"[Set 2 - T4] Queue FIFO={q.dequeue()}, Stack LIFO={st.pop()}")

    amounts = [rng.uniform(1.0, 50_000.0) for _ in range(100_000)]
    t0 = time.perf_counter()
    d_res = minmax_dnc(amounts, 0, len(amounts) - 1)
    t_dnc = (time.perf_counter() - t0) * 1000
    t0 = time.perf_counter()
    f_res = minmax_brute(amounts)
    t_br = (time.perf_counter() - t0) * 1000
    print(f"[Set 2 - T5] DnC={d_res} ({t_dnc:.2f} ms) | Brute={f_res} ({t_br:.2f} ms)")


if __name__ == "__main__":
    main()