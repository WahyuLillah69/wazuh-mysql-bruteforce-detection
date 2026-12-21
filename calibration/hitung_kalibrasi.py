from datetime import datetime

ts = [datetime.fromisoformat(l.strip().replace('Z', '+00:00')).timestamp()
      for l in open('k_error_ts.txt') if l.strip()]

runs = [[ts[0]]]
for a, b in zip(ts, ts[1:]):
    if b - a > 100:
        runs.append([b])
    else:
        runs[-1].append(b)

def detected(run, N, T):
    for i in range(len(run)):
        c = sum(1 for j in range(i + 1) if run[i] - run[j] <= T)
        if c >= N:
            return True
    return False

normal = [r for r in runs if len(r) <= 4]
attack = [r for r in runs if len(r) == 10]
print(len(runs), len(normal), len(attack))
print("N   T     DR      FPR")
for N in [3, 4, 5, 6, 8]:
    for T in [30, 60, 120]:
        dr = sum(detected(r, N, T) for r in attack) / len(attack) * 100
        fpr = sum(detected(r, N, T) for r in normal) / len(normal) * 100
        print(f"{N}   {T:<4} {dr:5.1f}%  {fpr:5.1f}%")
