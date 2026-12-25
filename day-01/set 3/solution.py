import random
import time


def linear_search_patient(records, pid):
    for r in records:
        if r["id"] == pid:
            return r
    return None


def binary_search_patient(sorted_records, pid):
    lo, hi = 0, len(sorted_records) - 1
    while lo <= hi:
        mid = (lo + hi) // 2
        val = sorted_records[mid]["id"]
        if val == pid:
            return sorted_records[mid]
        if val < pid:
            lo = mid + 1
        else:
            hi = mid - 1
    return None


def selection_sort_appts(appts):
    arr = list(appts)
    swaps = 0
    for i in range(len(arr)):
        min_idx = i
        for j in range(i + 1, len(arr)):
            key_j = (arr[j]["urgency"], arr[j]["arrival"])
            key_m = (arr[min_idx]["urgency"], arr[min_idx]["arrival"])
            if key_j < key_m:
                min_idx = j
        if min_idx != i:
            arr[i], arr[min_idx] = arr[min_idx], arr[i]
            swaps += 1
    return arr, swaps


def quick_sort_appts(appts):
    swaps = [0]

    def _qs(arr, lo, hi):
        if lo >= hi:
            return
        pivot = arr[hi]
        p_key = (pivot["urgency"], pivot["arrival"])
        i = lo
        for j in range(lo, hi):
            if (arr[j]["urgency"], arr[j]["arrival"]) <= p_key:
                if i != j:
                    arr[i], arr[j] = arr[j], arr[i]
                    swaps[0] += 1
                i += 1
        if i != hi:
            arr[i], arr[hi] = arr[hi], arr[i]
            swaps[0] += 1
        _qs(arr, lo, i - 1)
        _qs(arr, i + 1, hi)

    copy = list(appts)
    _qs(copy, 0, len(copy) - 1)
    return copy, swaps[0]


def detect_double_bookings(bookings):
    seen = set()
    conflicts = []
    for patient_id, slot in bookings:
        key = (patient_id, slot)
        if key in seen:
            conflicts.append(key)
        else:
            seen.add(key)
    return conflicts


class TokenQueue:
    def __init__(self):
        self._q = []
        self._head = 0

    def enqueue(self, token):
        self._q.append(token)

    def dequeue(self):
        if self._head >= len(self._q):
            return None
        val = self._q[self._head]
        self._head += 1
        return val


class HistoryStack:
    def __init__(self):
        self._s = []

    def push(self, pid):
        self._s.append(pid)

    def pop(self):
        return self._s.pop() if self._s else None


# Task 5: DP for max non-overlapping appointments (intervals: (start, end, label))
def max_appointments_dp(intervals):
    intervals = sorted(intervals, key=lambda x: x[1])
    n = len(intervals)
    dp = [0] * n
    for i in range(n):
        include = 1
        # latest non-overlapping interval ending <= start[i]
        for j in range(i - 1, -1, -1):
            if intervals[j][1] <= intervals[i][0]:
                include += dp[j]
                break
        dp[i] = max(include, dp[i - 1] if i > 0 else 0)
    return dp[-1] if n else 0


def main():
    rng = random.Random(42)
    patients = [{"id": i, "name": f"P-{i}"} for i in range(1, 20_001)]
    queries = [rng.randint(1, 20_000) for _ in range(1_000)]

    t0 = time.perf_counter()
    for q in queries:
        linear_search_patient(patients, q)
    t_lin = (time.perf_counter() - t0) * 1000

    t0 = time.perf_counter()
    for q in queries:
        binary_search_patient(patients, q)
    t_bin = (time.perf_counter() - t0) * 1000
    print(f"[Set 3 - T1] 1,000 lookups -> Linear: {t_lin:.2f} ms | Binary: {t_bin:.2f} ms")

    appts = [
        {"id": k, "urgency": rng.randint(1, 3), "arrival": rng.randint(480, 1020)}
        for k in range(1, 801)
    ]
    t0 = time.perf_counter()
    _, s_swaps = selection_sort_appts(appts)
    t_sel = (time.perf_counter() - t0) * 1000

    t0 = time.perf_counter()
    _, q_swaps = quick_sort_appts(appts)
    t_q = (time.perf_counter() - t0) * 1000
    print(f"[Set 3 - T2] Selection: {t_sel:.2f} ms ({s_swaps} swaps) | Quick: {t_q:.2f} ms ({q_swaps} swaps)")

    bookings = [("P1", "10:00"), ("P2", "10:00"), ("P1", "10:00"), ("P3", "11:00")]
    print("[Set 3 - T3] Double bookings:", detect_double_bookings(bookings))

    tq = TokenQueue()
    tq.enqueue("T-101")
    tq.enqueue("T-102")
    hs = HistoryStack()
    hs.push("P1")
    hs.push("P5")
    print(f"[Set 3 - T4] Next token={tq.dequeue()}, Last viewed={hs.pop()}")

    slots = [(9, 10, "A"), (9, 12, "B"), (10, 11, "C"), (11, 13, "D")]
    print("[Set 3 - T5] Max non-overlapping appointments (DP):", max_appointments_dp(slots))


if __name__ == "__main__":
    main()