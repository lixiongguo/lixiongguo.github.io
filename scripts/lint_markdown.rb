#!/usr/bin/env ruby
# frozen_string_literal: true

# 离线跑一遍 Markdown 渲染门禁（不需要 Jekyll，也不写任何文件）。
#   ruby scripts/lint_markdown.rb                  # 扫 _posts / _drafts / 根目录 *.md
#   ruby scripts/lint_markdown.rb _posts/Math      # 只扫指定目录
#
# 检查规则见 _plugins/markdown_lint.rb；行内公式里的 | 会先按
# _plugins/math_pipe_guard.rb 的规则规范化后再检查，因此报出来的都是
# 构建时真的会坏、且无法自动修复的写法。

require 'pathname'
require 'yaml'

ROOT = Pathname.new(__dir__).parent
require ROOT.join('_plugins/math_pipe_guard').to_s
require ROOT.join('_plugins/markdown_lint').to_s

# 与构建时一致：跳过 _config.yml 里 markdown_lint.ignore_paths 登记的存量文件
ignore = []
config_file = ROOT.join('_config.yml')
if File.exist?(config_file)
  begin
    section = YAML.safe_load(File.read(config_file, encoding: 'UTF-8'), permitted_classes: [], aliases: true)['markdown_lint']
    ignore = Array(section.is_a?(Hash) ? section['ignore_paths'] : nil).map(&:to_s)
  rescue StandardError => e
    warn "读取 _config.yml 失败，忽略白名单：#{e.message}"
  end
end

targets = ARGV.empty? ? ['_posts', '*.md'] : ARGV
files = targets.flat_map do |target|
  path = ROOT.join(target).to_s
  if File.directory?(path)
    Dir.glob(File.join(path, '**', '*.{md,markdown}'))
  else
    Dir.glob(path)
  end
end.uniq.sort

if files.empty?
  warn '没有匹配到 Markdown 文件'
  exit 0
end

Jekyll::MarkdownLint.source_root = ROOT.to_s

skipped = 0
issues = files.flat_map do |file|
  rel = Pathname.new(file).relative_path_from(ROOT).to_s.tr('\\', '/')
  if ignore.any? { |pat| rel.include?(pat.tr('\\', '/')) }
    skipped += 1
    next []
  end
  Jekyll::MarkdownLint.check(File.read(file, encoding: 'UTF-8'), rel)
end

if issues.empty?
  puts "MarkdownLint: #{files.length - skipped} 个文件全部通过（白名单跳过 #{skipped} 个）"
  exit 0
end

by_rule = issues.group_by(&:rule)
issues.each do |i|
  puts "#{i.path}:#{i.line} [#{i.rule}] #{i.message}"
end
puts
puts "合计 #{issues.length} 处隐患，涉及 #{issues.map(&:path).uniq.length} 个文件"
puts by_rule.map { |rule, list| "#{rule}=#{list.length}" }.join('  ')
exit 1
