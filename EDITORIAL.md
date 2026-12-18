# Guía editorial

Para crear un borrador en español, desde la raíz del repositorio ejecutá:

```sh
ruby scripts/new_post.rb --title "Título de la nota" --lang es --tags dotnet,azure
```

El borrador queda en `_drafts/` y no se publica automáticamente. Para verlo en local, ejecutá `bundle exec jekyll serve --drafts`. Al terminar, movelo a `_posts/AÑO/` con un nombre `AAAA-MM-DD-slug.markdown` y revisá la fecha y la imagen.

El generador acepta `--lang en` y `--image posts/ruta/imagen.png`. Sin imagen utiliza `covers/default.png`. Se pueden usar las portadas de `assets/img/covers/` para notas de .NET, Azure, IA y blockchain. Son fondos reutilizables de 1200 × 630 y se regeneran con `python3 scripts/generate_covers.py`. Para crear una portada con título para redes en macOS, ejecutá:

```sh
swift scripts/create_social_cover.swift assets/img/covers/azure.png "Título del artículo" assets/img/covers/mi-articulo.png
```

Podés usar la imagen en la nota con `img: covers/mi-articulo.png`, o conservar la imagen del artículo y asignar la portada para redes con `social_image: covers/mi-articulo.png` en el front matter.

Antes de publicar, revisá el texto y las fuentes, y ejecutá `ruby scripts/validate_front_matter.rb` y `ruby scripts/check_social_images.rb`. Si la nota pertenece a una serie, incorporá sus URL en `_data/series.yml`. Para actualizar proyectos o temas, editá `projects.html` o `_data/topics.yml`.
