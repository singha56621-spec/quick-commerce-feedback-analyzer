import os, sys
import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import URL, create_engine

load_dotenv()

company = sys.argv[1].lower()

# 1. Merge clean reviews with LLM tags
clean = pd.read_csv(f"data/{company}_clean.csv", parse_dates=["date", "week"])
tags = pd.read_csv(f"data/{company}_tags.csv")
reviews_df = clean.merge(tags, on="id", how="inner")

# 2. Read raw weekly volume table
volume_df = pd.read_csv(f"data/{company}_weekly_volume.csv", parse_dates=["week"])

# 3. Push both tables into MySQL
url = URL.create(
    "mysql+pymysql",
    username="root",
    password=os.getenv("MYSQL_PASSWORD"),
    host="localhost",
    database="feedback",
)
engine = create_engine(url)

reviews_df.to_sql(f"{company}_reviews", engine, if_exists="replace", index=False)
volume_df.to_sql(f"{company}_weekly_volume", engine, if_exists="replace", index=False)

print(f"Loaded {len(reviews_df):,} rows -> {company}_reviews")
print(f"Loaded {len(volume_df):,} rows -> {company}_weekly_volume")