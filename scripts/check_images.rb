#!/usr/bin/env ruby
# frozen_string_literal: true

# 图片引用体检（构建门禁 check 不到的那部分：不存在的本地图、失效的 OSS 图）。
#   ruby scripts/check_images.rb           # 只查本地：/imgs/ 缺文件、相对路径引用
#   ruby scripts/check_images.rb --oss     # 额外联网 HEAD 检查 OSS 链接是否 404
#
# 说明：MarkdownLint 的 R4/R7 已在构建时兜住「本机绝对路径」和「/imgs/ 缺文件」，
# 本脚本补上需要联网的一环，并给出建议改写的路径。

require 'net/http'
require 'uri'

OSS_PREFIX = 'https://lgximgs.oss-cn-beijing.aliyuncs.com/images/'
ROOT = File.expand_path('..', __dir__)
check_oss = ARGV.include?('--oss')

Dir.chdir(ROOT)

files = Dir.glob('_posts/**/*.md') + Dir.glob('_drafts/**/*.md') + Dir.glob('*.md')
refs = []

files.each do |f|
  File.readlines(f, chomp: true).each_with_index do |line, i|
    line.scan(/!\[[^\]]*\]\(([^)\s]+)\)/).each { |(u)| refs << [f, i + 1, u] }
    line.scan(/<img\b[^>]*?src\s*=\s*["']([^"']+)["']/).each { |(u)| refs << [f, i + 1, u] }
  end
end
refs.reject! { |(_f, _l, u)| u.start_with?('data:') }

problems = 0

local_missing = refs.select { |(_f, _l, u)| u.start_with?('/imgs/') }
                    .reject { |(_f, _l, u)| File.exist?(File.join('imgs', File.basename(u))) }
unless local_missing.empty?
  puts "本地图片缺失（#{local_missing.length}）："
  local_missing.each { |f, l, u| puts "  #{f}:#{l}  #{u}" }
  problems += local_missing.length
end

relative = refs.select { |(_f, _l, u)| u.match?(%r{\A(\.\./)+}) }
unless relative.empty?
  puts "相对路径引用（#{relative.length}，页面 URL 层级深，基本必然 404，建议改成 /imgs/ 或 /assets/）："
  relative.first(10).each { |f, l, u| puts "  #{f}:#{l}  #{u}" }
  puts "  …其余 #{relative.length - 10} 处省略" if relative.length > 10
  problems += relative.length
end

if check_oss
  oss = refs.select { |(_f, _l, u)| u.start_with?(OSS_PREFIX) }.uniq { |r| r[2] }
  bad = []
  queue = Queue.new
  oss.each { |r| queue << r }
  lock = Mutex.new

  Array.new(8) do
    Thread.new do
      loop do
        f, l, u = begin
          queue.pop(true)
        rescue ThreadError
          break
        end
        code = begin
          uri = URI(u)
          Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 10, read_timeout: 20) do |http|
            http.head(uri.path).code
          end
        rescue StandardError => e
          "ERR(#{e.class})"
        end
        lock.synchronize { bad << [f, l, u, code] } unless code == '200'
      end
    end
  end.each(&:join)

  unless bad.empty?
    puts "OSS 上取不到（#{bad.length}，共检查 #{oss.length}）："
    bad.sort_by { |r| [r[0], r[1]] }.each do |f, l, u, code|
      hint = File.exist?(File.join('imgs', File.basename(u))) ? '，本地有该文件，可直接改用 /imgs/' : '，本地也没有，需补图'
      puts "  #{code} #{f}:#{l}  #{File.basename(u)}#{hint}"
    end
    problems += bad.length
  end
  puts "OSS 检查完成：#{oss.length} 个链接"
end

if problems.zero?
  puts "图片体检通过：#{refs.length} 处引用"
else
  puts "合计 #{problems} 处问题"
  exit 1
end
