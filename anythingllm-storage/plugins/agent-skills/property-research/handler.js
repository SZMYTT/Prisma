module.exports.runtime = {
  handler: async function ({ address, asking_price, estimated_rent }) {
    const callerId = 'property-research-v1.0.0';
    this.introspect(`${callerId} researching property at ${address}`);

    // Calculate yield if rent provided
    let yieldInfo = '';
    if (estimated_rent) {
      const annualRent = estimated_rent * 12;
      const grossYield = ((annualRent / asking_price) * 100).toFixed(2);
      const meetsTarget = parseFloat(grossYield) >= 6;
      yieldInfo = `
## Yield Calculation
- Monthly rent estimate: £${estimated_rent}
- Annual rent: £${annualRent.toLocaleString()}
- Gross yield: **${grossYield}%**
- Meets 6% target: ${meetsTarget ? '✅ YES' : '❌ NO'}`;
    }

    // Build Rightmove search URL for the area
    const searchQuery = encodeURIComponent(address);
    const rightmoveUrl = `https://www.rightmove.co.uk/property-for-sale/find.html?searchType=SALE&searchLocation=${searchQuery}`;
    const soldPricesUrl = `https://www.rightmove.co.uk/house-prices/${encodeURIComponent(address)}.html`;

    return `# Property Research: ${address}

## Key Details
- Asking price: £${asking_price.toLocaleString()}
${yieldInfo}

## Research Links (open these to gather data)
- [Rightmove listings](${rightmoveUrl})
- [Sold prices in area](${soldPricesUrl})
- [DVLA flood risk](https://check-long-term-flood-risk.service.gov.uk/postcode)
- [Land Registry](https://www.gov.uk/search-house-prices)
- [Planning history](https://www.planningportal.co.uk/)

## Checklist
- [ ] Check comparable sold prices (last 12 months, same street/area)
- [ ] Verify freehold (not leasehold)
- [ ] Check lease length if leasehold (reject if <85 years)
- [ ] Check flood zone
- [ ] Check planning history for issues
- [ ] Get rental estimate from Rightmove/Zoopla rental section
- [ ] Calculate final yield once rent confirmed

## Notes
Run @agent with this output to get a full structured report saved to your property workspace.`;
  }
};
