# Hugo(content/ko) -> Jekyll Chirpy(_posts) 일회성 변환 스크립트
# usage: ruby migrate.rb <hugo_site_root> <jekyll_site_root>
require "yaml"
require "date"
require "fileutils"
require "uri"

SRC, DST = ARGV
CONTENT = File.join(SRC, "content/ko")
abort "usage: migrate.rb SRC DST | --test" unless SRC == "--test" || (SRC && DST && Dir.exist?(CONTENT))

def split_front(text)
  m = text.match(/\A---\s*\n(.*?)\n---\s*\n/m) or return [{}, text]
  [YAML.safe_load(m[1], permitted_classes: [Date, Time]) || {}, m.post_match]
end

def section_title(dir)
  f = File.join(dir, "_index.md")
  return nil unless File.exist?(f)
  split_front(File.read(f))[0]["title"]&.to_s&.strip
end

# ---------- 수식 ----------
# kramdown은 $$...$$만 수식으로 보고, 수식 안의 | 를 표 구분자로 오해하므로 \vert 로 바꿈
def tex(s) = s.gsub("\\|", "\\Vert ").gsub("|", "\\vert ")

def convert_math(text)
  out = +""
  text.split(/(`\$\$[\s\S]+?\$\$`|`\$[^`$][^`]*?\$`|`\\\([\s\S]+?\\\)`|\$\$[\s\S]+?\$\$)/).each do |part|
    body, display = case part
      when /\A`\$\$([\s\S]+)\$\$`\z/ then [$1, true]
      when /\A`\$([\s\S]+)\$`\z/     then [$1, false]
      when /\A`\\\(([\s\S]+)\\\)`\z/ then [$1, false]
      when /\A\$\$([\s\S]+)\$\$\z/   then [$1, true]
      else out << part; next
    end
    out << "$$#{tex(body.strip)}$$"
    out << "\u0000" if display # 표시: 줄 전체가 수식이면 블록으로 띄움
  end
  # 줄 전체가 $$..$$ 하나뿐인 경우만 앞뒤 빈 줄을 넣어 블록 수식으로
  out.gsub(/^(\$\$[\s\S]+?\$\$)\u0000[ \t]*$/) { "\n#{$1}\n" }.delete("\u0000")
end

# ---------- Hugo shortcode ----------
PROMPT = { "info" => "info", "note" => "info", "success" => "tip", "tip" => "tip", "warning" => "warning", "danger" => "danger", "error" => "danger" }

def quote(inner, kind, title = nil)
  lines = inner.strip.lines.map(&:rstrip)
  lines.unshift("**#{title}**", "") if title
  "\n" + lines.map { |l| l.empty? ? ">" : "> #{l}" }.join("\n") + "\n{: .prompt-#{kind} }\n"
end

def convert_shortcodes(t)
  t = t.gsub(/\{\{<\s*expand\s+"([^"]*)"\s*>\}\}(.*?)\{\{<\s*\/\s*expand\s*>\}\}/m) do
    "\n<details markdown=\"1\">\n<summary>#{$1}</summary>\n\n#{$2.strip}\n\n</details>\n"
  end
  t = t.gsub(/\{\{<\s*notice\s+(\w+)(?:\s+"([^"]*)")?\s*>\}\}(.*?)\{\{<\s*\/\s*notice\s*>\}\}/m) do
    quote($3, PROMPT.fetch($1, "info"), $2)
  end
  t = t.gsub(/\{\{<\s*alert\s+([^>]*)>\}\}(.*?)\{\{<\s*\/\s*alert\s*>\}\}/m) do
    attrs, inner = $1, $2
    quote(inner, PROMPT.fetch(attrs[/theme="(\w+)"/, 1], "warning"))
  end
  t.gsub(/\{\{<\s*img\s+([^>]*?)\s*\/?>\}\}/) do
    a = $1.scan(/(\w+)="([^"]*)"/).to_h
    w = a["width"].to_s[/\d+/]
    "![#{a['caption'] || a['alt']}](#{a['src']})" + (w ? "{: width=\"#{w}\" }" : "")
  end
end

# ---------- kramdown 차이 보정 (코드블록 밖에서만) ----------
LIST = /^\s{0,3}([-*+]|\d+\.)\s/
SEP = /^\s*\|?\s*:?-+:?\s*(\|\s*:?-+:?\s*)*\|?\s*$/

def escape_pipes(line)
  # 인라인 코드 밖의 | 만 이스케이프 (kramdown은 구분선 없이도 | 있는 줄을 표로 만듦)
  line.split(/(`[^`]*`)/).map.with_index { |s, i| i.odd? ? s : s.gsub(/(?<!\\)\|/, "\\|") }.join
end

def fix_blocks(text)
  lines = text.lines.map(&:chomp)
  out = []
  fence = false
  i = 0
  while i < lines.size
    l = lines[i]
    if l =~ /^\s*(```|~~~)/
      fence = !fence
      out << l; i += 1; next
    end
    if fence
      out << l; i += 1; next
    end
    if l.include?("|") && l !~ /^\s*\$\$/
      j = i
      j += 1 while j < lines.size && lines[j].include?("|") && lines[j] !~ /^\s*(```|~~~)/
      block = lines[i...j]
      out.concat(block.any? { _1 =~ SEP } ? block : block.map { escape_pipes(_1) })
      i = j; next
    end
    # kramdown은 문단 바로 뒤의 목록을 목록으로 안 봄 → 빈 줄 삽입
    prev = out.last
    out << "" if l =~ LIST && prev && !prev.strip.empty? && prev !~ LIST && prev !~ /^\s/ && prev !~ /^\s*(```|~~~)/
    out << l
    i += 1
  end
  out.join("\n") + "\n"
end

def convert_highlight(t)
  t.gsub(/\{\{<\s*highlight\s+(\w+)[^>]*>\}\}\n?(.*?)\{\{<\s*\/\s*highlight\s*>\}\}/m) { "```#{$1.downcase}\n#{$2.chomp}\n```" }
end

def convert_body(t)
  # shortcode는 코드블록을 감싸기도 하므로 분리 전에 변환
  t = convert_shortcodes(convert_highlight(t))
  # 코드블록은 건드리지 않도록 분리
  parts = t.split(/(^[ \t]*```.*?^[ \t]*```[ \t]*$)/m)
  parts = parts.map.with_index { |p, i| i.odd? ? p : convert_math(p) }
  fix_blocks(parts.join).gsub(/\n{3,}/, "\n\n")
end

if SRC == "--test"
    raise "inline" unless convert_math("a `$p(x|y)$` b") == "a $$p(x\\vert y)$$ b"
    raise "display" unless convert_math("t\n`$$x$$`\nu") == "t\n\n$$x$$\n\nu"
    raise "inline $$" unless convert_math("a $$x$$ b") == "a $$x$$ b"
    raise "code" unless convert_body("```r\ndf$a + `$x$`\n```\n") == "```r\ndf$a + `$x$`\n```\n"
    raise "pipe" unless escape_pipes("A | `a|b`") == "A \\| `a|b`"
    raise "list" unless fix_blocks("text\n- a\n- b") == "text\n\n- a\n- b\n"
    puts "self-test ok"
  exit
end

# ---------- 글 목록 ----------
files = Dir.glob("#{CONTENT}/{posts,blog}/**/*.{md,markdown,html}").reject { File.basename(_1) == "_index.md" }
posts = files.filter_map do |f|
  fm, body = split_front(File.read(f))
  next if fm["draft"] == true
  rel = f.delete_prefix("#{CONTENT}/")
  dirs = File.dirname(rel).split("/")
  stem = File.basename(rel, ".*")
  cats = if dirs.first == "blog" then ["Blog"]
         else dirs[1..].each_index.map { |k| section_title(File.join(CONTENT, *dirs[0..k + 1])) || dirs[k + 1] } end
  date = fm["date"] || `git -C #{SRC} log --diff-filter=A --format=%cI -- "#{f}"`.lines.last&.strip
  { src: f, ext: File.extname(f), fm: fm, body: body, stem: stem, cats: cats.first(2), date: date,
    old_url: "/" + (dirs + [stem]).join("/").downcase + "/" }
end

# 슬러그 중복이면 상위 폴더명을 붙임
counts = posts.map { _1[:stem].downcase }.tally
posts.each do |p|
  s = p[:stem].downcase.gsub(/[^a-z0-9_\-]+/, "-")
  p[:slug] = counts[p[:stem].downcase] > 1 ? "#{File.basename(File.dirname(p[:src])).downcase}-#{s}" : s
end
URLS = posts.to_h { [_1[:old_url], "/posts/#{_1[:slug]}/"] }

def relink(t, missing)
  t = t.gsub(%r{href="(/(?:posts|blog)/[^"#]*?)/?(#[^"]*)?"}) { URLS["#{$1.downcase}/"] ? "href=\"#{URLS["#{$1.downcase}/"]}#{$2}\"" : $& }
  t.gsub(%r{\]\((/(?:posts|blog)/[^)#\s]*?)/?(#[^)]*)?\)}) do
    old, anchor = "#{$1.downcase}/", $2
    if URLS[old] then "](#{URLS[old]}#{anchor})" else missing << old; "](#{old}#{anchor})" end
  end
end

FileUtils.mkdir_p("#{DST}/_posts")
missing = []
used_images = []
posts.each do |p|
  d = p[:date].is_a?(String) ? DateTime.parse(p[:date]) : p[:date].to_datetime
  fm = { "title" => p[:fm]["title"].to_s, "date" => d.strftime("%Y-%m-%d %H:%M:%S %z"), "categories" => p[:cats] }
  tags = Array(p[:fm]["tags"]).compact.map(&:to_s)
  fm["tags"] = tags.map(&:downcase) unless tags.empty?
  desc = p[:fm]["description"].to_s.strip
  fm["description"] = desc unless desc.empty? || desc =~ /^test|zdoc/i
  body = p[:ext] == ".html" ? convert_shortcodes(p[:body]) : convert_body(p[:body])
  body = relink(body, missing)
  used_images.concat(body.scan(%r{(?<=["(])/images/[^")\s]+}))
  ext = p[:ext] == ".html" ? ".html" : ".md"
  File.write("#{DST}/_posts/#{d.strftime('%Y-%m-%d')}-#{p[:slug]}#{ext}", fm.to_yaml + "---\n\n" + body.lstrip)
end

# 참조된 이미지만 복사 + R Markdown 결과물 폴더
used_images.uniq.each do |u|
  src = File.join(SRC, "static", URI.decode_www_form_component(u)) rescue File.join(SRC, "static", u)
  src = File.join(SRC, "static", u) unless File.exist?(src)
  if File.exist?(src)
    FileUtils.mkdir_p(File.dirname(File.join(DST, src.delete_prefix("#{SRC}/static/"))))
    FileUtils.cp(src, File.join(DST, src.delete_prefix("#{SRC}/static/")))
  else
    missing << u
  end
end
%w[ko rmarkdown-libs].each { FileUtils.cp_r(File.join(SRC, "static", _1), DST) }
FileUtils.cp(File.join(SRC, "static/images/profile.png"), File.join(DST, "images/profile.png"))

File.write("#{DST}/.url-map.yml", URLS.to_yaml) # 옛 주소 → 새 주소 (리다이렉트용)
puts "posts: #{posts.size}, images: #{used_images.uniq.size}"
puts "unresolved: #{missing.uniq.join(', ')}" unless missing.empty?
