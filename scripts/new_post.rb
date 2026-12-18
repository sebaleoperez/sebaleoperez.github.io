#!/usr/bin/env ruby
# Create a draft in _drafts. Supply --title, --lang, --tags and optional --image.
require 'optparse'
require 'date'
require 'fileutils'
require 'yaml'
options = { lang: 'es', image: 'covers/default.png' }
OptionParser.new do |parser|
  parser.banner = 'Usage: ruby scripts/new_post.rb --title "Título" --lang es --tags dotnet,azure [--image path.png]'
  parser.on('--title TITLE') { |value| options[:title] = value }
  parser.on('--lang LANG') { |value| options[:lang] = value }
  parser.on('--tags TAGS') { |value| options[:tags] = value.split(',').map(&:strip).reject(&:empty?) }
  parser.on('--image PATH') { |value| options[:image] = value }
end.parse!
abort 'Provide --title and --tags, and use es or en for --lang.' unless options[:title] && options[:tags]&.any? && %w[es en].include?(options[:lang])
image = options[:image]
abort 'Image not found under assets/img.' unless image.start_with?('https://') || File.file?(File.join('assets/img', image))
slug = options[:title].downcase.unicode_normalize(:nfkd).gsub(/\p{Mn}/, '').gsub(/[^a-z0-9]+/, '-').gsub(/\A-|-\z/, '')
abort 'The title must contain letters or numbers.' if slug.empty?
FileUtils.mkdir_p('_drafts')
path = File.join('_drafts', "#{slug}#{options[:lang] == 'en' ? '-en' : ''}.markdown")
abort "File already exists: #{path}" if File.exist?(path)
front = { 'layout' => 'post', 'title' => options[:title], 'date' => Time.now.strftime('%Y-%m-%d %H:%M:%S %z'), 'tags' => [(options[:lang] == 'es' ? 'español' : 'english'), *options[:tags]].uniq, 'img' => image, 'lang' => options[:lang] }
File.write(path, YAML.dump(front) + "---\n\n")
puts "Created #{path}"
