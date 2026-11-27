require 'date'
require 'liquid'
require 'nokogiri'
require 'yaml'

ROOT = File.expand_path('..', __dir__)
SITE = File.expand_path(ARGV.fetch(0, '_site'), ROOT)

def assert(condition, message)
  raise message unless condition
end

def eligible?(paper)
  paper['corresponding_author'] == true && paper['ccf_rank'] == 'A' && paper['publication_track'] == 'main'
end

papers = Dir.glob(File.join(ROOT, '_publications', '*.md')).map do |path|
  data = YAML.safe_load(File.read(path).split('---', 3)[1], permitted_classes: [Date, Time])
  data.merge('path' => path, 'id' => File.basename(path, '.md'))
end
papers.each do |paper|
  value = paper.fetch('publication_sort_date')
  assert(value.is_a?(String) && value.match?(/\A\d{4}(?:-\d{2}(?:-\d{2})?)?\z/), "Invalid date precision: #{paper['id']}")
  Date.iso8601(value.split('-').values_at(0, 1, 2).map.with_index { |part, i| part || (i.zero? ? nil : '01') }.join('-'))
  assert(paper.fetch('publication_date_source').start_with?('https://'), "Missing date evidence: #{paper['id']}")
end

template = Liquid::Template.parse(File.read(File.join(ROOT, '_includes', 'publication-order.html')))
fixtures = [
  { 'id' => 'valid', 'publication_sort_date' => '2026-06', 'corresponding_author' => true, 'ccf_rank' => 'A', 'publication_track' => 'main' },
  { 'id' => 'findings', 'publication_sort_date' => '2026-12', 'corresponding_author' => true, 'ccf_rank' => 'A', 'publication_track' => 'findings' },
  { 'id' => 'not-corresponding', 'publication_sort_date' => '2026-11', 'corresponding_author' => false, 'ccf_rank' => 'A', 'publication_track' => 'main' },
  { 'id' => 'b-venue', 'publication_sort_date' => '2026-10', 'corresponding_author' => true, 'ccf_rank' => 'B', 'publication_track' => 'main' },
  { 'id' => 'journal', 'publication_sort_date' => '2026-09', 'corresponding_author' => true, 'ccf_rank' => 'A', 'publication_track' => 'journal' }
].map { |paper| paper.merge('path' => paper['id']) }
context = Liquid::Context.new('site' => { 'publications' => fixtures })
template.render!(context)
assert(context['featured_publication']['id'] == 'valid', 'Non-main, non-A, or non-corresponding work was featured')
ties = %w[a b c].map { |id| { 'id' => id, 'path' => id, 'publication_sort_date' => '2026-09' } }
context = Liquid::Context.new('site' => { 'publications' => ties })
template.render!(context)
assert(context['publications_by_date'].map { |paper| paper['id'] } == %w[c b a], 'Same-date order is not deterministic')
context = Liquid::Context.new('site' => { 'publications' => fixtures.reject { |paper| paper['id'] == 'valid' } })
template.render!(context)
assert(context['featured_publication'].nil?, 'Missing eligible work should not produce a featured item')
puts 'PASS eligibility and ties: non-qualifying fixtures excluded; same-date order deterministic'

by_title = papers.to_h { |paper| [paper.fetch('title').strip, paper] }
featured = papers.select { |paper| eligible?(paper) }.max_by { |paper| [paper['publication_sort_date'], paper['path']] }
orders = []
%w[publications cv].each do |page|
  html = Nokogiri::HTML(File.read(File.join(SITE, page, 'index.html')))
  links = html.css('h3.archive__item-title > a')
  titles = links.map { |link| link.text.strip }
  assert(titles.length == papers.length && titles.uniq.length == papers.length, "Lost or duplicated publications on #{page}")
  assert(titles.sort == by_title.keys.sort, "Publication content changed on #{page}")
  assert(!featured || titles.first == featured['title'], "Incorrect featured publication on #{page}")
  rest = featured ? titles.drop(1) : titles
  dates = rest.map { |title| by_title.fetch(title).fetch('publication_sort_date') }
  assert(dates == dates.sort.reverse, "Remaining publications are not chronological on #{page}")
  links.each { |link| assert(link['href'] == by_title.fetch(link.text.strip).fetch('doi'), "Changed publication URL: #{link.text.strip}") }
  html.css('a').select { |link| link.text.strip == 'Download Paper' }.each do |link|
    href = link['href'].to_s.strip
    assert(!href.empty?, 'Empty PDF download link')
    next if href.match?(%r{\Ahttps?://}) && !href.start_with?('https://dominatorx.github.io/')
    local = href.delete_prefix('https://dominatorx.github.io').sub(%r{\A/}, '')
    assert(File.file?(File.join(SITE, local)), "Missing local PDF: #{href}")
  end
  orders << titles
  puts "PASS #{page}: #{titles.length} unique papers, qualified first item, descending dates and preserved links"
end
assert(orders.uniq.length == 1, 'CV and publications use different orders')
assert(!File.exist?(File.join(SITE, 'local')), 'Private maintenance files were published')
puts "FEATURED: #{featured&.fetch('title')}"
