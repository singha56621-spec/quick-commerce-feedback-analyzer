# Executive Memo: Quick-Commerce Customer Pain Points & Fix Priorities

**Prepared by:** Arpit Kumar | **Date:** December 2026  
**Scope:** 128,400 raw Google Play reviews (113,200 Blinkit; 15,200 Zepto; Sep 29 – Dec 29, 2026) | 6,566 LLM-tagged reviews (86.5% unseen holdout accuracy)

---

## Executive Summary
Star ratings alone mask what actually drives churn. Across 12 full weeks (Oct 5 – Dec 21, 2026), Blinkit maintained a strong raw average rating (4.11–4.21; 13.1%–15.1% 1-star) compared to Zepto (3.30–3.53; 32.7%–38.6% 1-star), with no single-week outage distorting either platform. However, tagging customer text reveals two urgent priorities for Blinkit: **order quality** is the #1 driver of 1-star anger, while **pricing/fee backlash** is the fastest-growing issue and the only major category where Blinkit lags Zepto.

---

## Top 3 Recommended Fixes (Blinkit, with Zepto Benchmark)

| Priority | Issue | Evidence (Blinkit vs. Zepto) | Root-Cause Hypothesis | Recommended Fix | Impact / Effort | Owning Team | Success Metric |
|---|---|---|---|---|---|---|---|
| **1** | **Order Quality (`quality`)** | **#1 Priority Score (1,031)**; 299 reviews (9.2% share), **1.55 avg rating**, **22.9% of all 1-star reviews**. On Zepto, `quality` hits 22.3% share and **32.7% of 1-star reviews** (1.28 rating)—showing how fast fulfillment errors erode brand trust. | Rushed dark-store picking under 10-minute SLAs causes wrong, missing, damaged, or near-expiry items, especially on multi-item and fresh-produce baskets. | Add barcode scan verification on high-error SKUs, mandate tamper-evident seals on bags, and run expiry-date audits on top-complained dark stores. | **High Impact / Medium Effort** | Dark-Store Operations & Supply Chain | Missing/wrong/damaged item rate per 1,000 orders; `quality` 1-star share |
| **2** | **Fee & Pricing Friction (`pricing`)** | **#1 by volume (395 reviews, 12.1% share)** and **fastest-growing issue (+2.7 pp, 10.7% → 13.5%)**. Only major category where Blinkit performs worse than Zepto (9.1% share, +2.1 pp). Higher avg rating (2.54) indicates irritation before outright churn. | Stacking handling, small-cart, and surge fees at the final checkout screen creates "sticker shock," eroding perceived value even when delivery works well. | Show all-in fee estimates earlier on the cart bar, consolidate small add-on fees into one transparent line item, and A/B test a loyalty/free-delivery threshold for repeat buyers. | **High Impact / Low–Med Effort** | Growth, Pricing & Product | Checkout drop-off rate; 30-day repeat order rate; `pricing` review share |
| **3** | **Post-Order Resolution (`support` + `refund`)** | Lowest ratings on Blinkit (**1.27 avg rating** each); combined **24.5% of all 1-star reviews** (13.1% support + 11.4% refund), with `refund` trending up (+0.8 pp). Zepto's 1.07 support rating (15.4% of 1-star) confirms chatbot walls trigger permanent defection. | Customers who receive wrong or missing items hit rigid chatbot loops and photo-rejection errors when requesting refunds, turning a minor fulfillment mistake into a 1-star review. | Auto-approve instant refunds/replacements under ₹250 for verified low-abuse customers, and add a 1-tap human escalation path when photo upload fails twice. | **High Impact / Low Effort** | Customer Experience (CX) & Trust/Safety | First-contact resolution rate (FCR); median refund turnaround time; post-ticket CSAT |

---

## Internal Data Needed Next (Before Full Rollout)
Public reviews identify *what* frustrates users, not exact financial loss. Internally, I would join these themes with:
1. **30-day retention drop** after a missing/damaged item vs. a denied refund ticket.
2. **Dark-store-level defect rates** to verify whether `quality` complaints cluster in specific cities or warehouses.
3. **Cart-to-checkout abandonment** before and after handling/surge fee changes.

## Key Limitations & Methodological Notes
* **Selection & length bias:** App-store reviewers skew strongly toward extreme experiences. Filtering out reviews under 4 words (e.g., *"good app"*) shifted Blinkit's 1-star share from 14.2% (raw) to 30.1% (sampled)—appropriate for diagnosing complaints, but not a proxy for overall customer satisfaction.
* **Hypotheses, not causal proof:** Review text surfaces symptoms; root causes above must be validated against internal ops and funnel logs.
* **Single-label & language boundaries:** Multi-complaint reviews (e.g., missing item + rejected refund) were assigned one primary category, and English Play Store scrapes still contain Hinglish and regional-script reviews (e.g., Tamil/Marathi), where the LLM performed well on sentiment/app bugs but showed lower precision on `other` (42.3%) and `payment` (37.5%).
