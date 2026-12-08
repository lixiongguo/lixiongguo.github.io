# frozen_string_literal: true

# 行内公式 $...$ 有两类会被 kramdown 静默改坏的写法，本插件在渲染前规范化：
#
# ① 裸 | ：kramdown 当作表格列分隔符，整行可能被误判为 <table>，$ 配对被截断，
#    后续公式全部裸露成源码。→ 规范化为 \vert（|| 规范化为 \Vert）。
# ② 反斜杠 ：kramdown 视 \ 为转义符，行内公式里的 \\ 会被折成单个 \，
#    于是 \begin{pmatrix}0&-1\\1&0\end{pmatrix} 变成 0&-1\1&0，
#    MathJax 解析失败、整段裸露成源码（表格单元格里尤其常见）。
#    → 把行内公式内的反斜杠连写长度翻倍，kramdown 折叠后 MathJax 拿到的仍是原文。
#    （对 \sigma 这类单个反斜杠同样安全：\\sigma 折叠后仍等于 \sigma）
# ③ 星号 ：kramdown 把公式里的 * 当斜体定界符，一行里出现两个 ^*（\phi^*、x^*）
#    就会凭空插进 <em>，把公式从中间劈开，后半段裸露成源码。→ 行内公式里的 * 改写为 \ast。
#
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
      return text if text.nil? || !(text.include?('|') || text.include?('$'))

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
        elsif ch == '*' && !guard.any? { |r| r.cover?(i) }
          # kramdown 会把公式里的 * 当成斜体定界符：一行里出现两个 ^* （如 \phi^*）就会
          # 凭空插进 <em>，把公式从中间劈开。改用 \ast，MathJax 渲染结果完全一致（∗）。
          i += 1
          star = '\ast'
          star += ' ' if math[i].to_s.match?(/[A-Za-z]/)
          out << star
        else
          out << ch
          i += 1
        end
      end

      double_backslashes(out)
    end

    # kramdown 对行内公式做转义处理：长度为 k 的反斜杠连写会折成 ceil(k/2) 个，
    # 于是 \\（矩阵换行）变成 \，MathJax 解析失败。这里把连写长度翻倍，
    # 折叠后刚好还原作者原意；单个 \sigma 翻倍后同样还原成 \sigma，不受影响。
    def double_backslashes(text)
      return text unless text.include?('\\')

      out = +''
      i = 0
      n = text.length

      while i < n
        if text[i] == '\\'
          j = i
          j += 1 while j < n && text[j] == '\\'
          # 反斜杠紧邻 $ 或 | 时不翻倍：\\$ 会让 kramdown 把 $ 当成公式边界，
          # \\| 会被 kramdown 当成未转义的列分隔符
          out << (['$', '|'].include?(text[j]) ? text[i...j] : '\\' * ((j - i) * 2))
          i = j
        else
          out << text[i]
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
    next if doc.content.nil? || !doc.content.match?(/[|$]/)

    normalized = Jekyll::MathPipeGuard.normalize(doc.content)
    doc.content = normalized if normalized != doc.content
  end

  Jekyll::Hooks.register :pages, :pre_render do |page, _payload|
    next if page.content.nil? || !page.content.match?(/[|$]/)

    normalized = Jekyll::MathPipeGuard.normalize(page.content)
    page.content = normalized if normalized != page.content
  end
end
