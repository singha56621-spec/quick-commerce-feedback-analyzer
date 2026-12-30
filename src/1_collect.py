import sys
from datetime import datetime, timedelta
import pandas as pd
from google_play_scraper import Sort, reviews

APPS = {
    "blinkit": "com.grofers.customerapp",
    "zepto": "com.zeptoconsumerapp",
}

company = sys.argv[1].lower()
cutoff = datetime.now() - timedelta(days=90)
rows, token = [], None

while len(rows) < 200_000:
    batch, token = reviews(
        APPS[company], lang="en", country="in",
        sort=Sort.NEWEST, count=200, continuation_token=token
    )
    if not batch:
        break
    for r in batch:
        rows.append({"date": r["at"], "rating": r["score"], "review": r["content"]})
    if batch[-1]["at"] < cutoff or not token:
        break

df = pd.DataFrame(rows)
df.to_csv(f"data/{company}_raw.csv", index=False)
print(f"Saved {len(df):,} reviews | Range: {df['date'].min()} to {df['date'].max()}")