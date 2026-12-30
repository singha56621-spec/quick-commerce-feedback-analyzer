import os, sys
import pandas as pd

company = sys.argv[1].lower()
df = pd.read_csv(f"data/{company}_clean.csv")
tags = pd.read_csv(f"data/{company}_tags.csv")
file = f"data/{company}_manual.csv"

CATS = ["payment", "refund", "delay", "quality", "app", "support", "pricing", "other", "none"]

if not os.path.exists(file):
    s = df[df["id"].isin(tags["id"])].sample(200, random_state=2)
    s[["id", "review"]].assign(my_category="").to_csv(file, index=False, encoding="utf-8-sig")
    print(f"Created {file} with 200 reviews. Fill 'my_category' in Excel, save, then run again.")
else:
    manual = pd.read_csv(file, encoding_errors="replace")
    m = manual[["id", "my_category"]].merge(df[["id", "review"]], on="id").merge(tags, on="id")
    m["my_category"] = m["my_category"].astype(str).str.strip().str.lower()

    bad = m[~m["my_category"].isin(CATS)]
    if len(bad) > 0:
        print(f"Warning: {len(bad)} rows have blank or misspelled categories (IDs: {bad['id'].tolist()[:10]})")

    m["correct"] = m["my_category"] == m["category"]
    print(f"\nOverall Accuracy: {m['correct'].mean():.1%} ({m['correct'].sum()} / {len(m)} reviews)")

    print("\n--- Accuracy by Category ---")
    summary = m.groupby("my_category")["correct"].agg(reviews="count", accuracy="mean")
    summary["accuracy"] = (summary["accuracy"] * 100).round(1)
    print(summary.sort_values("reviews", ascending=False).to_string())

    print("\n--- First 20 Mismatches ---")
    print(m[~m["correct"]][["id", "my_category", "category", "review"]].head(20).to_string(index=False))