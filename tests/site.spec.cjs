const { test, expect } = require('@playwright/test');
const AxeBuilder = require('@axe-core/playwright').default;

test.beforeEach(async ({ page }) => {
  await page.route(/^https?:\/\/(?!127\.0\.0\.1)/, route => route.abort());
});

for (const width of [390, 1366]) {
  test(`pages remain usable at ${width}px`, async ({ page }, testInfo) => {
    await page.setViewportSize({ width, height: 850 });
    for (const path of ['/es/', '/en/blog/', '/es/services/', '/es/topics/azure/', '/es/projects/', '/mejora-tu-programacion-con-github-copilot/']) {
      const response = await page.goto(path);
      expect(response.status(), path).toBe(200);
      await expect(page.locator('main h1:visible').first()).toBeVisible();
      expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(width);
    }
    await page.goto('/es/');
    await testInfo.attach(`home-${width}.png`, { body: await page.screenshot(), contentType: 'image/png' });
  });
}

test('localized links, language selection and existing post URLs', async ({ page }) => {
  await page.goto('/es/blog/');
  await expect(page.locator('html')).toHaveAttribute('lang', 'es');
  await expect(page.locator('link[rel=canonical]')).toHaveAttribute('href', 'https://sebaleoperez.github.io/blog/');
  await expect(page.locator('.archive-item:visible')).not.toHaveCount(0);
  await page.locator('#lang-switcher').click();
  await expect(page).toHaveURL(/\/en\/blog\/$/);
  await expect(page.locator('html')).toHaveAttribute('lang', 'en');
  await expect(page.locator('main h1')).toHaveText('All articles');
  await page.goto('/novedades-abril-2026/?lang=en');
  await expect(page.locator('html')).toHaveAttribute('lang', 'es');
  await expect(page.locator('h1')).toContainText('Abril 2026');
  await expect(page.locator('link[rel="canonical"]')).toHaveAttribute('href', /\/novedades-abril-2026\/$/);
});

test('search indexes article body and preserves filters', async ({ page }) => {
  await page.goto('/es/search/?q=observabilidad');
  await expect(page.locator('.search-result-item').first()).toBeVisible();
  await expect(page.locator('#searchInput')).toHaveValue('observabilidad');
  await page.locator('#searchInput').fill('copilot');
  await expect(page).toHaveURL(/q=copilot/);
});

test('mobile menu can be closed with Escape', async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 850 });
  await page.goto('/es/');
  const button = page.locator('#navbarHamburger');
  await button.click();
  await expect(button).toHaveAttribute('aria-expanded', 'true');
  await page.keyboard.press('Escape');
  await expect(button).toHaveAttribute('aria-expanded', 'false');
  await expect(button).toBeFocused();
});

test('main pages have no serious or critical automated accessibility violations', async ({ page }) => {
  for (const path of ['/es/', '/es/blog/', '/es/services/', '/es/search/']) {
    await page.goto(path);
    const results = await new AxeBuilder({ page }).withTags(['wcag2a', 'wcag2aa']).analyze();
    if (process.env.A11Y_REPORT) console.log(path, results.violations.map(v => `${v.id} (${v.impact}): ${v.nodes.map(n => n.target.join(' ')).join(', ')}`).join(', ') || 'no violations');
    expect(results.violations.filter(v => ['critical', 'serious'].includes(v.impact)), path).toEqual([]);
  }
});
