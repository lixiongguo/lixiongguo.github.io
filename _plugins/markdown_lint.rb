# frozen_string_literal: true

# Markdown 渲染门禁：抓那些会被 kramdown 静默改坏、但渲染前无法自动修复的写法。
# 自动修复由 _plugins/math_pipe_guard.rb 负责；本插件检查「修完之后」仍存在的问题。
#
# R1 裸管道   : 非表格块、非 $$ 块的行出现未转义 |  → kramdown 会把整行渲染成表格
# R2 表格列数 : 同一表格块内各行的未转义 | 数量不一致   → 单元格里的公式被切成多列
# R3 $ 配对   : 单行 $ 个数为奇数                    → 行内公式被截断，后续内容全裸
# R4 本地图床 : 图片 src 指向 /Users/、C:\、file://  → 站点上必然破图
# R5 $$ 未闭合: 显示公式块没有收尾的 $$               → 其后全部内容被当成公式
# R6 冲突标记 : 残留 <<<<<<< / >>>>>>>                 → 说明合并没做完，正文是重复/错乱的
# R7 图文件缺失: 引用 /imgs/xxx 但仓库里没有该文件     → 部署后必然破图（OSS 404 需用 scripts/check_images.rb --oss 查）
#
# 块结构用「配对扫描」判定（代码块按围栏开闭关、显示公式按 $$ 成对），
# 不用逐行奇偶状态机，避免个别不规范写法让整篇状态错位。
#
# 开发环境只报警；JEKYLL_ENV=production 且 markdown_lint.strict 为真时抛异常，
# 让 CI（.github/workflows/github-pages.yml）在部署前失败。

module Jekyll
  module MarkdownLint
    Issue = Struct.new(:path, :line, :rule, :message)

    FENCE_RE = /\A\s*(`{3,}|~{3,})/
    IMG_MD_RE = /!\[[^\]]*\]\(\s*<?([^)\s>]+)/
    IMG_HTML_RE = /<img\b[^>]*?\bsrc\s*=\s*["']([^"']+)["']/
    LOCAL_PATH_RE = %r{\A(/Users/|/home/|file://|[A-Za-z]:[\\/])}

    module_function

    # 站点源目录，用于解析 /imgs/xxx 是否真有文件
    def source_root
      @source_root || Dir.pwd
    end

    def source_root=(dir)
      @source_root = dir
    end

    # 返回 [Issue]，path 用于报错定位
    def check(text, path = nil)
      return [] if text.nil?

      text = Jekyll::MathPipeGuard.normalize(text) if defined?(Jekyll::MathPipeGuard)

      lines = text.split("\n", -1)
      issues = []
      skip = structural_skip(lines, issues, path)

      table_pipes = nil
      table_start = nil

      lines.each_with_index do |line, idx|
        next if skip[idx]

        lineno = idx + 1
        stripped = line.strip
        if stripped.empty?
          table_pipes = nil # 空行结束表格块，相邻两张不同列数的表不互相干扰
          next
        end

        count = pipe_count(line)

        if count >= 2
          if table_pipes.nil?
            table_pipes = count
            table_start = lineno
          elsif count != table_pipes
            issues << issue(path, lineno, 'R2',
                            "表格列数不一致（本行 #{count - 1} 列，表头 #{table_pipes - 1} 列，块开始于第 #{table_start} 行）：" \
                            '单元格内公式的 | 被当成了列分隔符')
          end
        else
          table_pipes = nil
          if count == 1
            issues << issue(path, lineno, 'R1',
                            '出现未转义 |：kramdown 会把整行渲染成表格。公式内改用 \\lvert…\\rvert，正文用 \\|')
          end
        end

        if stripped.start_with?('<<<<<<< ') || stripped.start_with?('>>>>>>> ')
          issues << issue(path, lineno, 'R6', '残留 Git 冲突标记：该文件合并未完成，正文可能重复或错乱')
        end

        # 行内 code 里的 $ 由 MathJax 跳过，不算公式定界符
        if dollar_count(strip_code_spans(line)).odd?
          issues << issue(path, lineno, 'R3', '单行 $ 个数为奇数：行内公式被截断，后续内容会裸露成源码')
        end

        (line.scan(IMG_MD_RE) + line.scan(IMG_HTML_RE)).each do |(src)|
          src = src.to_s
          if src.match?(LOCAL_PATH_RE)
            issues << issue(path, lineno, 'R4', "图片使用本机绝对路径 #{src}，部署后必然破图")
          elsif src.start_with?('/imgs/')
            file = File.join(source_root, 'imgs', File.basename(src))
            issues << issue(path, lineno, 'R7', "引用的图片 #{src} 在 imgs/ 下不存在") unless File.exist?(file)
          end
        end
      end

      issues.sort_by { |i| [i.line, i.rule] }
    end

    def issue(path, lineno, rule, message)
      Issue.new(path, lineno, rule, message)
    end

    # 标记 front matter、fenced code、显示公式块占用的行号
    def structural_skip(lines, issues, path)
      skip = {}
      n = lines.length
      i = 0

      if lines.first&.strip == '---'
        skip[0] = true
        i = 1
        while i < n
          skip[i] = true
          break if ['---', '...'].include?(lines[i].strip)

          i += 1
        end
        i += 1
      end

      while i < n
        stripped = lines[i].strip

        if (m = lines[i].match(FENCE_RE))
          close_re = /\A\s*#{Regexp.escape(m[1][0])}{#{m[1].length},}\s*\z/
          j = i + 1
          j += 1 while j < n && lines[j].match(close_re).nil?
          last = [j, n - 1].min
          (i..last).each { |k| skip[k] = true }
          i = last + 1
        elsif stripped.start_with?('$$')
          if stripped.length > 4 && stripped.end_with?('$$')
            skip[i] = true
            i += 1
          else
            j = i + 1
            j += 1 while j < n && !lines[j].strip.end_with?('$$')
            if j >= n
              issues << issue(path, i + 1, 'R5', '显示公式块 $$ 未闭合：其后内容会被整段当成公式')
              skip[i] = true
              i += 1
            else
              (i..j).each { |k| skip[k] = true }
              i = j + 1
            end
          end
        else
          i += 1
        end
      end

      skip
    end

    # 未转义的 | 个数
    def pipe_count(line)
      count = 0
      i = 0
      while i < line.length
        if line[i] == '\\'
          i += 2
        else
          count += 1 if line[i] == '|'
          i += 1
        end
      end
      count
    end

    def dollar_count(line)
      count = 0
      i = 0
      while i < line.length
        if line[i] == '\\'
          i += 2
        else
          count += 1 if line[i] == '$'
          i += 1
        end
      end
      count
    end

    # 去掉行内 code span（MathJax 不处理 code 内的 $）
    def strip_code_spans(line)
      line.gsub(/`+[^`]*`+/, '')
    end

    def markdown_files(site)
      docs = site.documents.select { |d| d.respond_to?(:content) }
      pages = site.pages.select { |p| p.respond_to?(:content) }
      (docs + pages).select do |item|
        path = item.respond_to?(:relative_path) ? item.relative_path : item.path
        path.to_s.match?(/\.(md|markdown)\z/i)
      end
    end

    def run!(site)
      self.source_root = site.source if site.respond_to?(:source)
      config = site.config['markdown_lint'] || {}
      ignore = Array(config['ignore_paths']).map(&:to_s)
      max_report = (config['max_report'] || 20).to_i
      strict = config.key?('strict') ? config['strict'] : true

      issues = []
      markdown_files(site).each do |item|
        path = (item.respond_to?(:relative_path) ? item.relative_path : item.path).to_s.sub(%r{\A/}, '')
        next if ignore.any? { |pat| path.include?(pat) }

        issues.concat(check(item.content, path))
      end

      return if issues.empty?

      files = issues.map(&:path).uniq
      Jekyll.logger.warn 'MarkdownLint:', "#{issues.length} 处渲染隐患，涉及 #{files.length} 个文件"
      issues.first(max_report).each do |i|
        Jekyll.logger.warn 'MarkdownLint:', "#{i.path}:#{i.line} [#{i.rule}] #{i.message}"
      end
      if issues.length > max_report
        Jekyll.logger.warn 'MarkdownLint:', "其余 #{issues.length - max_report} 处省略（调大 markdown_lint.max_report 查看）"
      end

      return unless strict && ENV.fetch('JEKYLL_ENV', 'development') == 'production'

      raise Jekyll::Errors::FatalException,
            "MarkdownLint 门禁失败：#{issues.length} 处渲染隐患（#{files.first(5).join(', ')} 等）。" \
            '运行 ruby scripts/lint_markdown.rb 查看完整清单，或在 _config.yml 设置 markdown_lint.strict: false 临时放行。'
    end
  end
end

if defined?(Jekyll::Hooks)
  Jekyll::Hooks.register :site, :post_read do |site|
    Jekyll::MarkdownLint.run!(site)
  end
end
