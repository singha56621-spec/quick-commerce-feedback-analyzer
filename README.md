# Quick-Commerce Customer Feedback Analyzer (Blinkit vs. Zepto)

An end-to-end Business Analytics pipeline that converts **128,400 raw Google Play reviews** into structured complaint categories using an LLM (Gemini), validates tagging accuracy on **400 hand-labeled reviews**, analyzes priority and trends in **MySQL**, and delivers a **Power BI executive dashboard** and **one-page business recommendation**.

## Business Problem
Star ratings alone do not explain *why* customers churn, and reading tens of thousands of reviews manually is impossible. Teams risk fixing the loudest complaint instead of the most damaging one.

**Core questions answered:**
1. Which customer issues are most common and most damaging to ratings?
2. Which issues are growing over time—and are spikes hidden by sampling?
3. Where does Blinkit underperform vs. Zepto, and what should leadership fix first?

---

## Pipeline Architecture
`Google Play Scraper (Python)` → `Cleaning, Volume Tracking & Stratified Sampling (Pandas)` → `Batched JSON Tagging (Gemini Flash-Lite)` → `Blind Manual Validation & Prompt A/B Testing` → `MySQL Views & Window-Function Analysis` → `Power BI Dashboard` → `Executive Recommendation Memo`

### Key Design Decisions
* **Dual-table sampling design:** Reviews are filtered to `>= 4 words`, deduplicated, and sampled up to **250/week** (~3,300/company) so weekly issue shares are apples-to-apples—while a separate `_weekly_volume` table preserves full raw review counts so sudden app outages are never hidden.
* **No PII stored:** Reviewer names and account IDs are stripped at collection time.
* **Reusable across apps:** Switching from Blinkit (`113,200` raw reviews) to Zepto (`15,200` raw reviews) requires changing a single CLI argument (`python src/1_collect.py zepto`).

---

## LLM Accuracy & Prompt Experiment
Rather than trusting AI tags blindly, prompts were benchmarked on 200 blind hand-labeled Blinkit reviews (`random_state=1`), refined via error analysis, and validated on a **fresh, unseen 200-review holdout set (`random_state=2`)**:

| Prompt Version | Sample | Accuracy | Key Learning |
|---|---|---|---|
| **Prompt A** (category names only) | 200 tuning reviews | 79.5% | Keyword traps on praise (e.g., *"fast delivery"* tagged as `delay`) |
| **Prompt B v1** (definitions only) | 200 tuning reviews | 77.5% | Undefined `other` boundary pushed rude riders & stockouts into `support`/`quality` |
| **Prompt B v2** (sentiment-first + rules + 4 examples) | 200 tuning reviews | 83.0% | Predicting sentiment before category eliminated most praise false-positives |
| **Final Holdout Check (Prompt B v2)** | **200 unseen reviews** | **86.5%** | `none`: 100%, `pricing`: 95.8%, `quality`: 92.9%, `support`: 100%; weaker on `other` (42.3%) & `payment` (37.5%) |

**Observed failure modes:** Multi-complaint reviews (e.g., wrong item + denied refund), mixed-tone reviews, and vague complaints without explicit category cues.

---

## Key Findings (Oct – Dec 2026)
* **Volume ≠ Severity:** On Blinkit, `pricing` had the most complaints (395), but `quality` ranked **#1 in Priority Score (1,031)** and drove **22.9% of all 1-star reviews** (`1.55` avg rating vs. `2.54` for pricing).
* **Rising Pricing Backlash:** `pricing` was the fastest-growing complaint over the last 6 weeks for both Blinkit (**+2.7 pp**, 10.7% → 13.5%) and Zepto (**+2.1 pp**, 8.1% → 10.2%), and the *only* major category where Blinkit trailed Zepto (`12.1%` vs. `9.1%`).
* **Zepto's Post-Order Crisis:** Three linked issues—`quality` (32.7%), `support` (15.4%, 1.07 rating), and `refund` (11.9%, 1.17 rating)—accounted for **60.0% of all Zepto 1-star reviews**.
* **Full recommendations:** See [`docs/recommendation_memo.md`](docs/recommendation_memo.md).

---

## Dashboard Previews

### Page 1: Executive Overview & Competitive Benchmark
![Executive Overview](dashboard/page1_overview.png)

### Page 2: Weekly Trends, Outage Check & Voice of Customer
![Trends and Voice of Customer](dashboard/page2_trends.png)

---

## Repository Structure
```text
feedback-analyzer/
├── src/
│   ├── 1_collect.py          # Collects 90 days of Play Store reviews (no PII)
│   ├── 2_clean.py            # Saves raw weekly volume + cleans & samples <=250/week
│   ├── 3_classify.py         # Batched Gemini JSON classification with checkpoint resume
│   ├── 4_check.py            # Blind manual sampling & per-category accuracy audit
│   └── 5_load.py             # Loads tagged reviews & raw volume tables to MySQL
├── sql/
│   └── analysis_queries.sql  # Combined views, priority score, 1-star share & trend queries
├── dashboard/
│   ├── feedback_dashboard.pbix
│   ├── page1_overview.png
│   └── page2_trends.png
├── docs/
│   └── recommendation_memo.md
├── requirements.txt
└── README.md