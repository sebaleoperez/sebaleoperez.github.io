#!/usr/bin/env ruby
require 'yaml'
require 'uri'
require 'pathname'
require 'json'
root = File.expand_path('..', __dir__)
site = File.join(root, '_site')
translations = YAML.safe_load(File.read(File.join(root, '_data/post_translations.yml')))
legacy = %w[/ /blog/ /about/ /services/ /talks/ /projects/ /search/ /series/ /topics/ /tags/ /page/2/]
posts = JSON.parse(File.read(File.join(site, "search.json"))).map { |post| post.fetch("url") }
paths = translations.keys + posts + legacy
missing = paths.uniq.reject do |url|
  file = url.end_with?('/') ? File.join(site, url.delete_prefix('/'), 'index.html') : File.join(site, url.delete_prefix('/'))
  File.file?(file)
end
abort "Missing existing URLs:\n#{missing.join("\n")}" unless missing.empty?
puts "Existing URL check passed for #{paths.uniq.size} paths."
