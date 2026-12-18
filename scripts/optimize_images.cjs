const fs = require('node:fs/promises');
const path = require('node:path');
const sharp = require('sharp');
const site = path.resolve('_site');
const images = path.join(site, 'assets', 'img');

async function walk(dir) {
  const result = [];
  for (const entry of await fs.readdir(dir, { withFileTypes: true })) {
    const name = path.join(dir, entry.name);
    if (entry.isDirectory()) result.push(...await walk(name));
    else result.push(name);
  }
  return result;
}

async function main() {
  const variants = new Map();
  for (const file of await walk(images)) {
    if (!/\.(png|jpe?g)$/i.test(file) || (await fs.stat(file)).size < 20000) continue;
    const metadata = await sharp(file).metadata();
    if (!metadata.width || metadata.width < 400) continue;
    const relative = path.relative(site, file).split(path.sep).join('/');
    const sources = [];
    for (const width of [400, 800, 1600].filter(w => w < metadata.width).concat([Math.min(metadata.width, 1600)]).filter((w, i, a) => a.indexOf(w) === i)) {
      const out = `${file}.${width}.webp`;
      await sharp(file).resize({ width, withoutEnlargement: true }).webp({ quality: 78 }).toFile(out);
      sources.push(`/${relative}.${width}.webp ${width}w`);
    }
    variants.set('/' + relative, sources.join(', '));
  }
  for (const file of (await walk(site)).filter(f => f.endsWith('.html'))) {
    const html = await fs.readFile(file, 'utf8');
    const transformed = html.replace(/<img\b[^>]*>/gi, tag => {
      if (/\bsrcset\s*=/i.test(tag)) return tag;
      const match = tag.match(/\bsrc=["']([^"']+)["']/i);
      if (!match || !variants.has(match[1])) return tag;
      const sizes = /\bsizes\s*=/i.test(tag) ? '' : ' sizes="100vw"';
      return tag.replace(/\s*\/?>(?=$)/, ` srcset="${variants.get(match[1])}"${sizes}>`);
    });
    if (html !== transformed) await fs.writeFile(file, transformed);
  }
  console.log(`Generated responsive WebP variants for ${variants.size} local images.`);
}
main().catch(error => { console.error(error); process.exitCode = 1; });
