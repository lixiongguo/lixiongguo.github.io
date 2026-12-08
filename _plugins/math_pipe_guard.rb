# frozen_string_literal: true

# 行内公式 $...$ 里的裸 | 会被 kramdown 当作表格列分隔符：
# 整行可能被误判为 <table>，$ 配对被截断，后续公式全部裸露成源码。
# 本插件在渲染前把行内公式中的 | 规范化为 \vert（|| 规范化为 \Vert），
# 源码保持原样可读；显示块 $$...$$、fenced code、行内 code 一律不动。
#
# 不做的事：非 math 上下文里的裸 | （正文/行内 code 中）kramdown 同样会切表格，
# 但那是作者意图之外的内容，交由 _plugins/markdown_lint.rb 报错。

module Jekyll
  module MathPipeGuard
    FENCE_RE = /\A\s*(`{3,}|~{3,})/
    COL_SPEC_ENVS = %w[array tabular tabularx arrayrule matrix pmatrix bmatrix Bmatrix vmatrix Vmatrix smallmatrix cases].freeze
    COL_SPEC_RE = /\\begin\{(#{COL_SPEC_ENVS.join('|')})\}/

    module_function

    def normalize(text)
      return text if text.nil? || !text.include?('|')

      fence = nil
      in_display = false

      lines = text.split("\n", -1).map do |line|
        stripped = line.strip

        if fence
          fence = nil if stripped.start_with?(fence) && stripped.delete('`~').empty?
          line
        elsif (m = line.match(FENCE_RE))
          fence = m[1]
          line
        elsif in_display
          in_display = false if stripped.end_with?('$$')
          line
        elsif stripped.start_with?('$$')
          open = line.index('$$')
          # 同一行能闭合就是单行显示块，其后可能还有行内公式，交给 normalize_inline
          single_line = !line.index('$$', open + 2).nil?
          in_display = true unless single_line
          single_line ? normalize_inline(line) : line
        elsif line.include?('$')
          normalize_inline(line)
        else
          line
        end
      end

      lines.join("\n")
    end

    # 逐字扫描一行：跳过行内 code span，只重写单 $ ... $ 之间的内容
    def normalize_inline(line)
      out = +''
      i = 0
      n = line.length

      while i < n
        ch = line[i]

        if ch == '`'
          j = i
          j += 1 while j < n && line[j] == '`'
          tick = line[i...j]
          close = line.index(tick, j)
          if close
            out << line[i...(close + tick.length)]
            i = close + tick.length
          else
            out << line[i..]
            break
          end
        elsif ch == '$' && line[i, 2] == '$$'
          close = line.index('$$', i + 2)
          if close
            out << line[i...(close + 2)]
            i = close + 2
          else
            out << line[i..]
            break
          end
        elsif ch == '$' && (i.zero? || line[i - 1] != '\\')
          close = math_close(line, i + 1)
          if close
            out << '$' << rewrite_math(line[(i + 1)...close]) << '$'
            i = close + 1
          else
            out << ch
            i += 1
          end
        else
          out << ch
          i += 1
        end
      end

      out
    end

    def math_close(line, from)
      i = from
      while i < line.length
        if line[i] == '$' && line[i, 2] != '$$' && line[i - 1] != '\\'
          return i
        end

        i += 1
      end
      nil
    end

    def rewrite_math(math)
      guard = col_spec_ranges(math)
      out = +''
      i = 0

      while i < math.length
        ch = math[i]

        if ch == '\\'
          out << math[i, 2].to_s
          i += 2
        elsif ch == '|' && !guard.any? { |r| r.cover?(i) }
          vert = math[i + 1] == '|' ? '\Vert' : '\vert'
          i += math[i + 1] == '|' ? 2 : 1
          # \vert 后面紧跟字母会被读成未定义的控制词（\vertf），必须留一个空格
          vert += ' ' if math[i].to_s.match?(/[A-Za-z]/)
          out << vert
        else
          out << ch
          i += 1
        end
      end

      out
    end

    # \begin{array}{c|c} 这类列格式里的 | 不能替换，否则破坏对齐
    def col_spec_ranges(math)
      ranges = []
      math.enum_for(:scan, COL_SPEC_RE).each do
        m = Regexp.last_match
        open = math.index('{', m.end(0))
        next unless open

        depth = 0
        j = open
        while j < math.length
          depth += 1 if math[j] == '{'
          depth -= 1 if math[j] == '}'
          break if depth.zero?

          j += 1
        end
        ranges << (open..j)
      end
      ranges
    end
  end
end

if defined?(Jekyll::Hooks)
  Jekyll::Hooks.register :documents, :pre_render do |doc|
    next if doc.content.nil? || !doc.content.include?('|')

    normalized = Jekyll::MathPipeGuard.normalize(doc.content)
    doc.content = normalized if normalized != doc.content
  end

  Jekyll::Hooks.register :pages, :pre_render do |page, _payload|
    next if page.content.nil? || !page.content.include?('|')

    normalized = Jekyll::MathPipeGuard.normalize(page.content)
    page.content = normalized if normalized != page.content
  end
end
