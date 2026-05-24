# MRP vs kanban vs min-max replenishment for small manufacturer

*Generated: 26 Apr 2026 11:35*

# Research Report: Replenishment Strategies for Small Manufacturers
**To:** Daniel, Inventory Manager (NNL)  
**Topic:** Comparing MRP, Kanban, and Min-Max Replenishment  

## Summary
*   **No "One Size Fits All":** The most efficient small manufacturers do not choose one method; they use a **hybrid approach**. Use MRP for complex finished goods (candles/fragrances) and Min-Max or Kanban for high-volume, stable raw materials (wax, wicks, jars).
*   **MRP is Push; Kanban is Pull:** MRP *predicts* what you need based on production schedules (Push), whereas Kanban *reacts* to actual consumption (Pull). Relying solely on MRP for everything creates "nervousness" in your supply chain when demand fluctuates.
   * **Min-Max is the "Safety Net":** It is the simplest form of automated replenishment, ideal for low-value, high-use items where the cost of a stockout outweighs the cost of holding slightly extra stock.
*   **Data Integrity is the Foundation:** Regardless of the method, your replenishment logic fails if your "lead times" and "safety stock" levels in MRP Easy are outdated or if your Google Sheets inventory layer isn't capturing real-time usage.

## What Good Looks Like
In a high-performing small manufacturing environment, inventory is managed via **segmented logic**:

1.  **Finished Goods (FG) – MRP Driven:** Since NNL has a production component, your finished candles should be planned using **MRP**. The system looks at sales orders (online/wholesale) and "explodes" the Bill of Materials (BOM) to calculate exactly how much wax, scent, and glass is needed for a specific production run.
2.  **High-Value/Low-Volume Raw Materials – MRP Driven:** Expensive fragrance oils or specialized packaging with long lead times should be managed via MRP to avoid tying up too much cash in "just-in-case" stock.
3.  **Low-Value/High-Volume Raw Materials – Min-Max/Kanban:** Items like wicks, labels, or standard glass jars should be managed via **Min-Max**. When the stock hits a "Minimum" (Reorder Point), a purchase is triggered to bring it back to a "Maximum." This reduces Daniel's cognitive load.
4.  **Integrated Visibility:** The "Golden Standard" is when physical usage (e.g., a production worker grabbing a jar) is recorded, which automatically updates the Google Sheets layer, which then alerts the MRP Easy system to trigger a replenishment.

## Where Daniel Likely Is Now
*   **The "Manual Override" Trap:** You likely spend significant time manually checking stock levels for "problem" items because the existing system (MRP Easy + Sheets) doesn't reflect real-time consumption.
*   **Reactive Procurement:** Instead of being "pushed" by a plan, you may be "reacting" to empty shelves, leading to urgent, expensive shipping costs to maintain the Monday shop replenishment cycle.
*   **Inconsistent Lead Times:** Your replenishment triggers are likely based on "gut feeling" or "last time I ordered" rather than calculated lead times + safety stock.
*   **Data Silos:** There is likely a gap between the *production* reality (what was actually used in the workshop) and the *inventory* record in the digital system.

## Immediate Actions (Implement this month)
1.  **ABC Categorization (The Quick Win):** Spend 2 hours categorizing your inventory.
    *   **Category A (High Value/Critical):** Fragrance oils, expensive vessels. *Strategy: MRP/Strict Control.*
    *   **Category B (Moderate):** Wax, specific labels. *Strategy: Min-Max.*
    *   **Category C (Low Value/Bulk):** Wicks, shipping boxes, cleaning supplies. *Strategy: Kanban/Large Min-Max.*
2.  **Audit 10 "Problem" Items:** Pick the 10 items that cause the most stress. Check their current "Minimum" level in MRP Easy. Calculate: `(Average Daily Usage × Lead Time in Days) + Safety Stock`. Update these 10 items immediately.
3.  **Standardize "Bin" Triggers:** For Category C items, place a physical marker (a brightly colored card or a piece of tape) inside the storage bin at the "Reorder Point." When the worker hits the tape, they alert Daniel. This is a zero-cost Kanban implementation.

## Medium-term Improvements (1-6 months)
1.  **Automated Reorder Alerts:** Use your **Google Apps Script** expertise to create a "Red Flag" dashboard. This script should compare current stock in MRP Easy against your newly defined Min-Max levels and email you a daily "To Order" list every Friday.
2.  **Lead Time Calibration:** Every 3 months, review your supplier performance. If a supplier's lead time has drifted from 14 to 21 days, update this in MRP Easy. This prevents the "MRP error" where the system thinks stock is arriving before it actually does.
3.  **BOM Accuracy Project:** Ensure that every production run in MRP Easy accurately "consumes" the raw materials. If the software isn't deducting the exact grams of wax used, your Min-Max logic will never be accurate.

## Tools & Resources
*   **MRP Easy:** Your core engine. Focus on mastering the "Reorder Point" and "Min-Max" features within the software.
*   **Google Sheets + Apps Script:** Use this as your "Intelligence Layer" to aggregate data from MRP Easy and create custom alerts that the standard ERP might lack.
*   **Physical Kanban Cards:** Simple, low-tech way to manage workshop consumables without needing to scan barcodes.
*   **Excel/Sheets Template:** Build a simple "Safety Stock Calculator" using the formula: `(Max Daily Usage × Max Lead Time) - (Avg Daily Usage × Avg Lead Time)`.

## AI & Automation Opportunities
*   **AI-Assisted Demand Forecasting:** You can export your historical sales data from MRP Easy/Shopify into a tool like **ChatGPT (Advanced Data Analysis)**. Ask it: *"Based on this 12-month sales history, what is the predicted demand for 'Lavender Candle' for the next 4 weeks, accounting for seasonality?"* Use this to adjust your "Max" levels.
*   **Automated Data Cleansing:** Use AI to identify discrepancies between your "Supplier Catalog" and your "Inventory Master List" (e.g., identifying duplicate entries or inconsistent naming conventions like "Lavender 200g" vs "200g Lavender").
*   **Automated Procurement Drafting:** Use Apps Script to take your "Daily To Order" list and automatically draft a "Request for Quote" or "Purchase Order" email in Gmail, ready for you to review and hit 'Send.'

---
## Sources
- [5 Keys to Establishing and Maintaining Optimal Target Inventory ...](https://opexsociety.org/body-of-knowledge/5-keys-to-establishing-and-maintaining-optimal-target-inventory-levels-for-each-item-in-each-location/)
- [Kanban vs MRP: What's the Key Differences - Procuzy | Cloud based ERP software for Manufacturers](https://procuzy.com/blog/kanban-vs-mrp-key-differences/)
- [Procurement Data Cleansing | LeanDNA](https://www.leandna.com/resource/procurement-data-cleansing/)
- [Item Planning Attributes - Oracle Help Center](https://docs.oracle.com/en/cloud/saas/supply-chain-and-manufacturing/25d/fapim/item-planning-attributes.html)
- [[PDF] An Assessment of Kanban, MRP, OPT (DBR) and DDMRP by Simulation](https://eprints.lancs.ac.uk/id/eprint/148818/1/PURE_DDMRP.pdf)