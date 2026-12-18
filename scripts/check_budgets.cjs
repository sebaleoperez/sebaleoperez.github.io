const fs = require('node:fs');
const limits = {
  '_site/index.html': 120 * 1024,
  '_site/search.json': 350 * 1024,
  '_site/assets/css/modern.css': 100 * 1024
};
let failed = false;
for (const [file, limit] of Object.entries(limits)) {
  const size = fs.statSync(file).size;
  console.log(`${file}: ${Math.round(size / 1024)} KB / ${Math.round(limit / 1024)} KB`);
  if (size > limit) failed = true;
}
if (failed) { console.error('Performance budget exceeded.'); process.exitCode = 1; }
