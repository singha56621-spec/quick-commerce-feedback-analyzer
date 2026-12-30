import sys
import pandas as pd

company = sys.argv[1].lower()
df = pd.read_csv(f"data/{company}_raw.csv", parse_dates=["date"])

# 1. Keep last 90 days and assign week start date
cutoff = df["date"].max() - pd.Timedelta(days=90)
df = df[df["date"] >= cutoff].copy()
df["week"] = df["date"].dt.to_period("W").dt.start_time

# 2. Save full raw weekly volume BEFORE sampling
weekly_vol = df.groupby("week", as_index=False).agg(
    total_reviews=("rating", "count"),
    one_star_reviews=("rating", lambda s: (s == 1).sum()),
    negative_reviews=("rating", lambda s: (s <= 2).sum()),
    avg_rating=("rating", lambda s: round(s.mean(), 2)),
)
weekly_vol.to_csv(f"data/{company}_weekly_volume.csv", index=False)

# 3. Clean text (drop blanks, <4 words, exact duplicates)
df = df.dropna(subset=["review"])
df["review"] = df["review"].astype(str).str.strip()
df = df[df["review"].str.split().str.len() >= 4]
df = df.drop_duplicates(subset=["review"])

# 4. Sample up to 250 reviews/week and lock permanent IDs
df = df.sample(frac=1, random_state=42).groupby("week", group_keys=False).head(250)
df = df.sort_values("date").reset_index(drop=True)
df.insert(0, "id", df.index + 1)

df.to_csv(f"data/{company}_clean.csv", index=False)
print(f"Saved {len(df):,} sampled reviews across {df['week'].nunique()} weeks.")