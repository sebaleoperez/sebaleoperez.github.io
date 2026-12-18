# frozen_string_literal: true

module Jekyll
  # Generate localized copies of the site's navigation pages while keeping
  # the original URLs available. Articles already have separate URLs.
  class LocalizedPages < Generator
    priority :low
    ROUTES = {
      '/' => '', '/blog/' => 'blog', '/about/' => 'about',
      '/services/' => 'services', '/talks/' => 'talks',
      '/projects/' => 'projects', '/search/' => 'search',
      '/series/' => 'series', '/topics/' => 'topics',
      '/topics/dotnet/' => 'topics/dotnet', '/topics/azure/' => 'topics/azure',
      '/topics/inteligencia-artificial/' => 'topics/inteligencia-artificial',
      '/topics/github-copilot/' => 'topics/github-copilot',
      '/topics/blockchain/' => 'topics/blockchain'
    }.freeze

    def generate(site)
      originals = site.pages.dup
      ROUTES.each do |url, route|
        source = originals.find { |page| page.url == url }
        unless source
          Jekyll.logger.warn 'LocalizedPages:', "Page #{url} not found"
          next
        end
        source.data['localized_original'] = true
        source.data['localized_route'] = route
        %w[es en].each do |lang|
          dir = [lang, route].reject(&:empty?).join('/')
          page = PageWithoutAFile.new(site, site.source, dir, 'index.html')
          page.content = source.content.dup
          page.data = source.data.dup.merge('lang' => lang, 'ui_lang' => lang,
                                            'localized_route' => route,
                                            'permalink' => "/#{dir}/")
          site.pages << page
        end
      end
    end
  end
end
