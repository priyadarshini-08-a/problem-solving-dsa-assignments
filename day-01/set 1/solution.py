import csv
import os
import random
import time
from collections import deque
from datetime import datetime, timedelta


def generate_orders_csv(path="orders.csv", n=50_000, seed=42):
    rng = random.Random(seed)
    base = datetime(2026, 12, 25, 9, 0, 0)
    with open(path, "w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f)
        writer.writerow(["orderId", "customerId", "amount", "createdAt"])
        for i in range(1, n + 1):
            oid = 100_000 + i
            cid = f"CUST-{rng.randint(1, 15_000):05d}"
            amt = round(rng.uniform(10.0, 2500.0), 2)
            ts = base + timedelta(seconds=rng.randint(0, 3600))
            writer.writerow([oid, cid, amt, ts.isoformat()])


def load_orders(path="orders.csv"):
    orders = []
    with open(path, "r", encoding="utf-8") as f:
        for row in csv.DictReader(f):
            orders.append({
                "orderId": int(row["orderId"]),
                "customerId": row["customerId"],
                "amount": float(row["amount"]),
                "createdAt": datetime.fromisoformat(row["createdAt"]),
            })
    return orders


# Task 1: Linear vs Binary Search
def linear_search_order(orders, target_id):
    for o in orders:
        if o["orderId"] == target_id:
            return o
    return None


def binary_search_order(sorted_orders, target_id):
    lo, hi = 0, len(sorted_orders) - 1
    while lo <= hi:
        mid = (lo + hi) // 2
        val = sorted_orders[mid]["orderId"]
        if val == target_id:
            return sorted_orders[mid]
        if val < target_id:
            lo = mid + 1
        else:
            hi = mid - 1
    return None


# Task 2: O(n^2) Insertion Sort & O(n log n) Merge Sort (descending by amount)
def insertion_sort_desc(orders):
    arr = list(orders)
    for i in range(1, len(arr)):
        key = arr[i]
        j = i - 1
        while j >= 0 and arr[j]["amount"] < key["amount"]:
            arr[j + 1] = arr[j]
            j -= 1
        arr[j + 1] = key
    return arr


def merge_sort_desc(orders):
    if len(orders) <= 1:
        return list(orders)
    mid = len(orders) // 2
    left = merge_sort_desc(orders[:mid])
    right = merge_sort_desc(orders[mid:])
    merged = []
    i = j = 0
    while i < len(left) and j < len(right):
        if left[i]["amount"] >= right[j]["amount"]:
            merged.append(left[i])
            i += 1
        else:
            merged.append(right[j])
            j += 1
    merged.extend(left[i:])
    merged.extend(right[j:])
    return merged


# Task 3: Duplicate Orders (same customerId, amount, same minute)
def find_duplicate_orders(orders):
    seen = {}
    dupes = []
    for o in orders:
        minute_bucket = o["createdAt"].strftime("%Y-%m-%d %H:%M")
        key = (o["customerId"], o["amount"], minute_bucket)
        if key in seen:
            dupes.append((seen[key], o["orderId"], key))
        else:
            seen[key] = o["orderId"]
    return dupes


# Task 4: Custom Stack & Queue vs Built-ins
class CustomStack:
    def __init__(self):
        self._data = []

    def push(self, item):
        self._data.append(item)

    def pop(self):
        return self._data.pop() if self._data else None


class CustomQueue:
    def __init__(self):
        self._data = []
        self._head = 0

    def enqueue(self, item):
        self._data.append(item)

    def dequeue(self):
        if self._head >= len(self._data):
            return None
        val = self._data[self._head]
        self._head += 1
        if self._head > 256 and self._head * 2 > len(self._data):
            self._data = self._data[self._head:]
            self._head = 0
        return val


# Task 5: Greedy vs DP Refund Change
def greedy_change(coins, amount):
    coins_sorted = sorted(coins, reverse=True)
    count = 0
    rem = amount
    for c in coins_sorted:
        take = rem // c
        count += take
        rem -= take * c
    return count if rem == 0 else -1


def dp_min_change(coins, amount):
    inf = amount + 1
    dp = [inf] * (amount + 1)
    dp[0] = 0
    for a in range(1, amount + 1):
        for c in coins:
            if c <= a and dp[a - c] + 1 < dp[a]:
                dp[a] = dp[a - c] + 1
    return -1 if dp[amount] == inf else dp[amount]


def main():
    path = "orders.csv"
    if not os.path.exists(path):
        generate_orders_csv(path, n=50_000)
    orders = load_orders(path)

    # Task 1
    sorted_by_id = sorted(orders, key=lambda x: x["orderId"])
    target = orders[-1]["orderId"]
    t0 = time.perf_counter()
    r1 = linear_search_order(orders, target)
    t_lin = (time.perf_counter() - t0) * 1000

    t0 = time.perf_counter()
    r2 = binary_search_order(sorted_by_id, target)
    t_bin = (time.perf_counter() - t0) * 1000
    print(f"[Set 1 - T1] Linear: {t_lin:.3f} ms | Binary: {t_bin:.5f} ms | Found={r1 is not None and r2 is not None}")

    # Task 2 (10,000 slice for O(n^2) feasibility)
    sample_10k = orders[:10_000]
    t0 = time.perf_counter()
    insertion_sort_desc(sample_10k[:2_000])  # scaled check; full 10k is ~seconds in pure Python
    t_ins_2k = (time.perf_counter() - t0) * 1000

    t0 = time.perf_counter()
    m_sorted = merge_sort_desc(sample_10k)
    t_merge = (time.perf_counter() - t0) * 1000

    t0 = time.perf_counter()
    b_sorted = sorted(sample_10k, key=lambda x: x["amount"], reverse=True)
    t_py = (time.perf_counter() - t0) * 1000
    print(f"[Set 1 - T2] Insertion(2k): {t_ins_2k:.1f} ms | Merge(10k): {t_merge:.1f} ms | Timsort(10k): {t_py:.1f} ms | Match={[x['orderId'] for x in m_sorted[:5]] == [x['orderId'] for x in b_sorted[:5]]}")

    # Task 3
    dupes = find_duplicate_orders(orders)
    print(f"[Set 1 - T3] Duplicate order pairs detected: {len(dupes)}")

    # Task 4
    st = CustomStack()
    st.push("edit_1:qty=2")
    st.push("edit_2:addr=Chennai")
    dq_stack = [st.pop(), st.pop()]
    q = CustomQueue()
    for o in orders[:5]:
        q.enqueue(o["orderId"])
    deque_q = deque(o["orderId"] for o in orders[:5])
    print(f"[Set 1 - T4] Undo stack={dq_stack} | Queue first={q.dequeue()} vs deque={deque_q.popleft()}")

    # Task 5
    coins = [1, 3, 4]
    amt = 6
    print(f"[Set 1 - T5] Coins={coins}, amt={amt} -> Greedy={greedy_change(coins, amt)}, DP={dp_min_change(coins, amt)}")


if __name__ == "__main__":
    main()