# ABC XYZ analysis for inventory prioritisation retail manufacturer

*Generated: 26 Apr 2026 11:43*

# Research Report: ABC XYZ Analysis for Inventory Prioritisation

## Summary
*   **Dual-Dimension Strategy:** ABC analysis focuses on **value** (revenue/cost), while XYZ analysis focuses on **predictability** (demand volatility). Combining them allows you to treat high-value, unpredictable items (AX) differently from high-value, steady items (AZ).
*   **Resource Allocation:** The primary goal is to stop "over-managing" low-value, steady items and instead focus Daniel’s limited time on high-risk, high-value categories.
*   **Actionable Segmentation:** Use the matrix to dictate procurement logic (e.g., "AX" items need safety stock and frequent reviews; "CZ" items can be managed via simple bulk reordering).
*   **Data-Driven Replenishment:** Moving from "gut feeling" to a matrix-based approach reduces stockouts in critical lines and identifies "dead stock" in the low-performing segments.

## What Good Looks Looks Like
In a mature manufacturing/retail environment, inventory is not managed as a single block, but via a **9-cell matrix** derived from the intersection of ABC and XYZ:

**1. The ABC Dimension (Value/Importance):**
*   **A-Items:** Top ~70-80% of total value/revenue, but only ~10-20% of SKU count. These require tight control and frequent cycle counts.
*   **B-Items:** Middle ~15-20% of value, representing ~30% of SKUs.
*   **C-Items:** Bottom ~5% of value, representing the bulk (~50%) of SKU count.

**2. The XYZ Dimension (Predictability/Volatility):**
*   **X-Items:** Constant demand, low coefficient of variation (CV). Easy to forecast.
*   **Y-Items:** Seasonal or trending demand. Requires more sophisticated forecasting (e.g., seasonal adjustments).
*   **Z-Items:** Erratic, "lumpy" demand. Very hard to forecast; requires high safety stock or "make-to-order" logic.

**3. The Integrated Strategy (The "Gold Standard"):**
*   **AX/AY (The Focus):** High value, high/med volatility. These drive NNL's profit. Strategy: Frequent reviews, high service levels, tight supplier management.
*   **CZ/CX (The Tail):** Low value, low/high volatility. Strategy: Minimal management, bulk orders, or even "discontinue" if they take up too much warehouse space.

## Where Daniel Likely Is Now
*   **Homogenous Management:** Treating a high-margin luxury candle (A-item) with the same replenishment urgency as a low-cost piece of packaging (C-item).
*   **Reactionary Ordering:** Using the "Monday replenishment cycle" to fix stockouts that happened last week, rather than using predictive visibility.
*   **Manual Complexity:** Using manual tracking or "gut feeling" for the "Z" items (seasonal/unpredictable), leading to either massive overstock or frequent stockouts.
*   **Data Silos:** MRP Easy holds the "truth" about stock, but the logic for *when* and *how much* likely sits in unlinked spreadsheets or Daniel's head.

## Immediate Actions (This Month)
*   **Step 1: Export & Aggregate:** Export a sales/usage report from **MRP Easy** for the last 6–12 months. Total the revenue (for ABC) and the Standard Deviation (for XYZ) per SKU.
*   **Step 2: The "Quick & Dirty" ABC:** Sort your SKUs by total revenue in Google Sheets. Assign "A" to the top 20% of revenue-generating items, "B" to the next 30%, and "C" to the rest.
*   **Step 3: Identify the "Z" items:** Look at your top 10 "A" items. Identify which ones have huge swings in monthly sales. Label these "Z". 
*   **Step 4: Apply a "Stop" Rule:** Identify any "C-Z" items (low value, erratic) that have had zero sales in 6 months. Flag these for potential discontinuation to free up cash and space.

## Medium-term Improvements (1-6 Months)
*   **Automated Matrix Calculation:** Upgrade the custom **Google Sheets + Apps Script** layer to automatically pull data from MRP Easy and recalculate the ABC-XYZ classification monthly.
*   **Differentiated Service Levels:** Set specific "Safety Stock" targets in MRP Easy based on the matrix. 
    *   *Example:* Target 98% availability for AX items; 85% for CZ items.
*   **Supplier Collaboration:** Use the ABC data to renegotiate terms. For "A" items, move toward more frequent, smaller deliveries to reduce holding costs. For "C" items, move toward larger, less frequent bulk orders to reduce admin effort.

## Tools & Resources
*   **MRP Easy:** The primary source of truth. Ensure all "Cost Price" and "Sales Revenue" fields are kept up to date to make ABC analysis accurate.
*   **Google Sheets (with Coefficient of Variation formula):** Use `=STDEV.P(range)/AVERAGE(range)` to calculate the "X, Y, or Z" rating for your items.
*   **Template Idea:** Build a "Replenishment Dashboard" in Sheets that flags any "A" item currently below its calculated safety stock threshold.

## AI & Automation Opportunities
*   **Automated Classification (Apps Script):** Use Apps Script to automatically run the ABC/XYZ math every Sunday night so that when Daniel opens his sheet on Monday morning, the "Priority List" for the replenishment cycle is already sorted.
*   **Demand Forecasting (AI):** For "Y" and "Z" items, use a simple AI/ML forecasting tool (or even ChatGPT's Advanced Data Analysis feature) to ingest historical CSV data from MRP Easy and predict seasonal peaks for NNL's fragrance lines.
*   **Anomaly Detection:** Implement a script that flags "A-item" stock levels that deviate suddenly from their historical mean, acting as an early warning system for potential stockouts before they hit the shop floor.

---
## Sources
- [ABC XYZ Analysis in Inventory Management: A Complete Guide with Excel ...](https://abcsupplychain.com/abc-xyz-analysis/)
- [Efficient inventory management in retail: ABC-XYZ approach using ...](https://medium.com/@alexandrdzhumurat/efficient-inventory-management-in-retail-abc-xyz-approach-using-python-and-polars-c47ca74fc721)
- [ABC XYZ Analysis: Definitive Guide with Formulas and Excel Template%](https://stockagile.com/en/blog/analysis-abc-xyz-products/)
- [ABC vs XYZ Analysis: Retail Inventory Management Guide - VasyERP](https://vasyerp.com/the-retail-guru/abc-vs-xyz-analysis)
- [ABC Analysis for Inventory Management | LeanDNA](https://www.leandna.com/resource/abc-analysis/)