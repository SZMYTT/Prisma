const fs = require('fs');
const path = require('path');

module.exports.runtime = {
  handler: async function ({ title, content, type = 'general' }) {
    this.introspect(`Saving research report: ${title}`);

    const timestamp = new Date().toISOString().split('T')[0];
    const safeTitle = title.replace(/[^a-z0-9]/gi, '_').toLowerCase();
    const filename = `${timestamp}_${safeTitle}.md`;

    // Save into AnythingLLM storage, organised by type
    const outputDir = path.join(process.env.STORAGE_DIR || '/app/server/storage', 'reports', type);
    
    try {
      fs.mkdirSync(outputDir, { recursive: true });
      const filepath = path.join(outputDir, filename);
      
      const fullContent = `# ${title}
*Generated: ${new Date().toLocaleString('en-GB')}*
*Type: ${type}*

---

${content}`;
      
      fs.writeFileSync(filepath, fullContent, 'utf8');

      // Notify via ntfy
      try {
        await fetch(`http://systemos-ntfy:80/systemOS`, {
          method: 'POST',
          body: `Research saved: ${title}`,
          headers: { 'Title': 'SystemOS Report', 'Priority': 'low' }
        });
      } catch (e) { /* ntfy notification is optional, don't fail if it's down */ }
      
      return `✅ Report saved successfully

**File:** \`reports/${type}/${filename}\`
**Location:** ${outputDir}

You can find this file in your AnythingLLM storage volume and upload it back to any workspace as a document for future reference.`;
    } catch (err) {
      return `❌ Failed to save report: ${err.message}`;
    }
  }
};
