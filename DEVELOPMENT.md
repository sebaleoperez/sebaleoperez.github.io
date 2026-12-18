# Desarrollo y verificación

El sitio usa Jekyll y Ruby según `.ruby-version`. Para trabajar en local:

```sh
bundle install
npm ci
bundle exec jekyll serve --livereload
```

Las páginas localizadas se generan en `/es/` y `/en/`. Las direcciones anteriores y las URLs de los artículos se conservan. Los artículos traducidos mantienen sus URLs y etiquetas `hreflang` existentes. Las páginas bajo `/es/` declaran como canónica su URL anterior, y las páginas bajo `/en/` tienen su propia URL canónica.

Para ejecutar las comprobaciones sobre el sitio generado:

```sh
bundle exec jekyll build
node scripts/optimize_images.cjs
ruby scripts/check_urls.rb
node scripts/check_budgets.cjs
npx playwright install chromium
npm test
```

En macOS, si preferís usar Brave ya instalado, ejecutá `CHROMIUM_PATH='/Applications/Brave Browser.app/Contents/MacOS/Brave Browser' npm test`. Las pruebas verifican rutas, idioma, búsqueda, menú con teclado, ancho de página y reglas automáticas de accesibilidad graves o críticas. Las capturas se adjuntan al resultado y se conservan en caso de falla en GitHub Actions.

La optimización se ejecuta después de generar `_site`, tanto en CI como en el despliegue. Produce variantes WebP para imágenes locales compatibles y agrega `srcset` al HTML generado. Las imágenes originales y las URLs para compartir se conservan. Las imágenes externas no se procesan. Al usar `jekyll serve` sin ejecutar el optimizador se muestran las originales.

Los presupuestos de `scripts/check_budgets.cjs` miden el tamaño sin comprimir del HTML principal, el índice de búsqueda y el CSS. No reemplazan una medición de Core Web Vitals con usuarios reales. La verificación de URLs cubre los artículos del índice, las traducciones y las páginas principales.
