# frozen_string_literal: true

module Ara305
  # Resposta estruturada do agente: resultado, explicação e LaTeX.
  Result = Struct.new(:operation, :prompt, :expression, :result, :latex, :steps, keyword_init: true) do
    def to_h
      {
        operation: operation, prompt: prompt, expression: expression,
        result: result, latex: latex, steps: steps
      }
    end

    def render
      lines = [
        "ARA 305 · #{operation}",
        "  Entrada  : #{expression}",
        "  Resultado: #{result}"
      ]
      unless steps.empty?
        lines << "  Passo a passo:"
        steps.each_with_index { |step, i| lines << "    #{i + 1}. #{step}" }
      end
      lines << "  LaTeX    : #{latex}"
      lines.join("\n")
    end
  end

  # Agente especializado em álgebra linear: matrizes, vetores e sistemas.
  #
  #   agent = Ara305::Agent.new
  #   agent.solve("determinante de [[1, 2], [3, 4]]").result # => "-2"
  #
  # Toda a aritmética é exata (Rational): inversas e sistemas devolvem
  # frações, nunca aproximações decimais silenciosas.
  class Agent
    NAME = "ARA 305"
    DESCRIPTION = "Agente especializado em álgebra linear: matrizes, vetores e sistemas lineares."

    def solve(prompt)
      text = prompt.to_s.strip.gsub(/\s+/, " ")
      raise ArgumentError, "Escreva um pedido, por exemplo: 'determinante de [[1, 2], [3, 4]]'." if text.empty?

      lower = text.downcase
      case lower
      when /sistema/ then solve_system(text)
      when /autovalor|eigen/ then eigenvalues(text)
      when /determinante|\bdet\b/ then determinant_result(text)
      when /inversa|inverter/ then inverse_result(text)
      when /transposta|transpor/ then transpose_result(text)
      when /posto|\brank\b/ then rank_result(text)
      when /tra[çc]o|\btrace\b/ then trace_result(text)
      when /produto escalar|produto interno/ then dot_result(text)
      when /produto vetorial/ then cross_result(text)
      when /[âa]ngulo/ then angle_result(text)
      when /norma|m[óo]dulo do vetor/ then norm_result(text)
      when /som(ar|e)|adi[çc][ãa]o/ then add_result(text)
      when /multipli|produto/ then multiply_result(text)
      else analyze(text)
      end
    end

    # ---------------------------------------------------------- parsing
    # Aceita [[1, 2], [3, 4]] e também o estilo [1 2; 3 4].
    def extract_matrices(text)
      chunks = []
      index = 0
      while index < text.length - 1
        if text[index, 2] == "[["
          depth = 0
          finish = index
          while finish < text.length
            depth += 1 if text[finish] == "["
            depth -= 1 if text[finish] == "]"
            finish += 1
            break if depth.zero?
          end
          chunks << text[index...finish]
          index = finish
        else
          index += 1
        end
      end
      return chunks.map { |chunk| parse_matrix(chunk) } unless chunks.empty?

      singles = text.scan(/\[[^\[\]]*;[^\[\]]*\]/)
      singles.map { |chunk| parse_matrix(chunk) }
    end

    def parse_matrix(chunk)
      inner = chunk.strip.sub(/\A\[/, "").sub(/\]\z/, "")
      rows =
        if inner.include?(";")
          inner.split(";")
        else
          inner.scan(/\[([^\[\]]*)\]/).flatten
        end
      matrix = rows.map { |row| row.split(/[,\s]+/).reject(&:empty?).map { |n| parse_number(n) } }
      validate_matrix!(matrix)
      matrix
    end

    def extract_vectors(text)
      text.scan(/(?<!\[)\[([-\d.,\s\/]+)\](?!\])/).flatten.map do |chunk|
        chunk.split(/[,\s]+/).reject(&:empty?).map { |n| parse_number(n) }
      end
    end

    def parse_number(token)
      Rational(token.tr(",", "."))
    rescue ArgumentError
      raise ArgumentError, "Não entendi o número '#{token}'."
    end

    # -------------------------------------------------------- operações
    def determinant_result(text)
      matrix = one_matrix(text)
      value = determinant(matrix)
      steps =
        case matrix.size
        when 1 then ["O determinante de uma matriz 1×1 é o próprio elemento."]
        when 2
          a, b = matrix[0]
          c, d = matrix[1]
          ["Uso det = a·d − b·c.", "det = #{fmt(a)}·#{fmt(d)} − #{fmt(b)}·#{fmt(c)} = #{fmt(value)}."]
        when 3 then ["Aplico a regra de Sarrus (diagonais principais menos secundárias)."]
        else ["Reduzo a matriz por eliminação gaussiana e multiplico a diagonal."]
        end
      build("Determinante", text, matrix, fmt(value), steps, latex: "\\det#{latex_matrix(matrix)} = #{fmt(value)}")
    end

    def inverse_result(text)
      matrix = one_matrix(text)
      square!(matrix, "inversa")
      det = determinant(matrix)
      raise ArgumentError, "Essa matriz é singular (det = 0), então não tem inversa." if det.zero?

      inverse = invert(matrix)
      steps = [
        "Confirmo que det = #{fmt(det)} ≠ 0, logo a inversa existe.",
        "Aplico Gauss-Jordan em [A | I] até obter [I | A⁻¹]."
      ]
      build("Matriz inversa", text, matrix, fmt_matrix(inverse), steps,
            latex: "#{latex_matrix(matrix)}^{-1} = #{latex_matrix(inverse)}")
    end

    def transpose_result(text)
      matrix = one_matrix(text)
      result = matrix.transpose
      steps = ["Troco linhas por colunas: o elemento (i, j) vira (j, i)."]
      build("Transposta", text, matrix, fmt_matrix(result), steps,
            latex: "#{latex_matrix(matrix)}^{T} = #{latex_matrix(result)}")
    end

    def rank_result(text)
      matrix = one_matrix(text)
      value = rank(matrix)
      steps = ["Escalono a matriz e conto as linhas não nulas: #{value}."]
      build("Posto (rank)", text, matrix, value.to_s, steps, latex: "\\operatorname{rank}#{latex_matrix(matrix)} = #{value}")
    end

    def trace_result(text)
      matrix = one_matrix(text)
      square!(matrix, "traço")
      diagonal = (0...matrix.size).map { |i| matrix[i][i] }
      value = diagonal.sum
      steps = ["Somando a diagonal principal: #{diagonal.map { |n| fmt(n) }.join(' + ')} = #{fmt(value)}."]
      build("Traço", text, matrix, fmt(value), steps, latex: "\\operatorname{tr}#{latex_matrix(matrix)} = #{fmt(value)}")
    end

    def eigenvalues(text)
      matrix = one_matrix(text)
      square!(matrix, "autovalores")
      raise ArgumentError, "Autovalores, nesta versão, para matrizes 2×2." unless matrix.size == 2

      trace = matrix[0][0] + matrix[1][1]
      det = determinant(matrix)
      discriminant = trace**2 - 4 * det
      steps = [
        "Monto o polinômio característico λ² − (traço)λ + det = 0.",
        "traço = #{fmt(trace)}, det = #{fmt(det)}, discriminante = #{fmt(discriminant)}."
      ]
      values =
        if discriminant >= 0
          root = Math.sqrt(discriminant.to_f)
          [((trace + root) / 2), ((trace - root) / 2)].map { |v| fmt_float(v) }
        else
          real = fmt(trace / 2)
          imag = fmt_float(Math.sqrt(-discriminant.to_f) / 2)
          ["#{real} + #{imag}i", "#{real} − #{imag}i"]
        end
      build("Autovalores", text, matrix, "λ = #{values.join(', λ = ')}", steps,
            latex: "\\lambda = #{values.join(', \\lambda = ')}")
    end

    def add_result(text)
      a, b = two_matrices(text)
      unless a.size == b.size && a[0].size == b[0].size
        raise ArgumentError, "Só dá para somar matrizes do mesmo tamanho."
      end

      result = a.each_with_index.map { |row, i| row.each_with_index.map { |v, j| v + b[i][j] } }
      steps = ["Somo elemento a elemento, posição a posição."]
      build("Soma de matrizes", text, a, fmt_matrix(result), steps,
            latex: "#{latex_matrix(a)} + #{latex_matrix(b)} = #{latex_matrix(result)}",
            expression: "#{fmt_matrix(a)} + #{fmt_matrix(b)}")
    end

    def multiply_result(text)
      matrices = extract_matrices(text)
      if matrices.size == 1
        scalar_match = text.match(/por\s+(-?[\d.,\/]+)\s*\z/i)
        raise ArgumentError, "Informe duas matrizes ou uma matriz e um escalar." unless scalar_match

        scalar = parse_number(scalar_match[1])
        result = matrices[0].map { |row| row.map { |v| v * scalar } }
        return build("Produto por escalar", text, matrices[0], fmt_matrix(result),
                     ["Multiplico cada elemento por #{fmt(scalar)}."], latex: latex_matrix(result))
      end

      a, b = matrices.first(2)
      unless a[0].size == b.size
        raise ArgumentError, "Dimensões incompatíveis: #{a.size}×#{a[0].size} não multiplica #{b.size}×#{b[0].size}."
      end

      result = Array.new(a.size) do |i|
        Array.new(b[0].size) { |j| (0...b.size).sum { |k| a[i][k] * b[k][j] } }
      end
      steps = [
        "Cada elemento é o produto escalar de uma linha de A por uma coluna de B.",
        "Resultado #{a.size}×#{b[0].size}."
      ]
      build("Produto de matrizes", text, a, fmt_matrix(result), steps,
            latex: "#{latex_matrix(a)}#{latex_matrix(b)} = #{latex_matrix(result)}",
            expression: "#{fmt_matrix(a)} × #{fmt_matrix(b)}")
    end

    def solve_system(text)
      body = text.sub(/\A.*?(?:sistema|:)\s*/i, "")
      equations = body.split(";").map(&:strip).reject(&:empty?)
      raise ArgumentError, "Use o formato: resolva o sistema 2x + y = 5; x - y = 1" if equations.empty?

      variables = equations.join(" ").scan(/[a-z]/i).map(&:downcase).uniq.sort
      augmented = equations.map do |equation|
        left, right = equation.split("=", 2)
        raise ArgumentError, "Equação sem '=': #{equation}" unless right

        coefficients = Hash.new(Rational(0))
        constant = parse_number(right.strip)
        left.gsub("-", "+-").split("+").map(&:strip).reject(&:empty?).each do |term|
          if (match = term.match(/\A(-?[\d.,\/]*)\s*([a-z])\z/i))
            coeff = match[1].empty? || match[1] == "-" ? (match[1] == "-" ? Rational(-1) : Rational(1)) : parse_number(match[1])
            coefficients[match[2].downcase] += coeff
          else
            constant -= parse_number(term)
          end
        end
        variables.map { |var| coefficients[var] } + [constant]
      end

      reduced = gauss_jordan(augmented, variables.size)
      solution = variables.each_with_index.map do |var, i|
        row = reduced.find { |r| r[i] == 1 && (0...variables.size).all? { |j| j == i || r[j].zero? } }
        raise ArgumentError, "O sistema não tem solução única." unless row

        "#{var} = #{fmt(row[-1])}"
      end
      steps = [
        "Monto a matriz aumentada nas variáveis #{variables.join(', ')}.",
        "Aplico Gauss-Jordan (aritmética exata, sem arredondamento).",
        "Leio a solução na última coluna."
      ]
      Result.new(operation: "Sistema linear", prompt: text, expression: equations.join("; "),
                 result: solution.join(", "), latex: solution.join(",\\ "), steps: steps)
    end

    def norm_result(text)
      vector = one_vector(text)
      squared = vector.sum { |v| v**2 }
      value = Math.sqrt(squared.to_f)
      steps = ["‖v‖ = √(#{vector.map { |v| "#{fmt(v)}²" }.join(' + ')}) = √#{fmt(squared)}."]
      build_vector("Norma do vetor", text, vector, fmt_float(value), steps)
    end

    def dot_result(text)
      a, b = two_vectors(text)
      value = a.each_with_index.sum { |v, i| v * b[i] }
      steps = ["Multiplico coordenada a coordenada e somo: #{a.each_with_index.map { |v, i| "#{fmt(v)}·#{fmt(b[i])}" }.join(' + ')}."]
      build_vector("Produto escalar", text, a, fmt(value), steps,
                   expression: "#{fmt_vector(a)} · #{fmt_vector(b)}")
    end

    def cross_result(text)
      a, b = two_vectors(text)
      raise ArgumentError, "Produto vetorial pede vetores de 3 coordenadas." unless a.size == 3 && b.size == 3

      result = [
        a[1] * b[2] - a[2] * b[1],
        a[2] * b[0] - a[0] * b[2],
        a[0] * b[1] - a[1] * b[0]
      ]
      steps = ["Uso a fórmula do determinante simbólico com i, j, k."]
      build_vector("Produto vetorial", text, a, fmt_vector(result), steps,
                   expression: "#{fmt_vector(a)} × #{fmt_vector(b)}")
    end

    def angle_result(text)
      a, b = two_vectors(text)
      dot = a.each_with_index.sum { |v, i| v * b[i] }.to_f
      norms = Math.sqrt(a.sum { |v| v.to_f**2 }) * Math.sqrt(b.sum { |v| v.to_f**2 })
      degrees = Math.acos((dot / norms).clamp(-1.0, 1.0)) * 180.0 / Math::PI
      steps = ["cos θ = (a·b) / (‖a‖‖b‖), depois aplico arccos."]
      build_vector("Ângulo entre vetores", text, a, "#{fmt_float(degrees)}°", steps,
                   expression: "#{fmt_vector(a)} e #{fmt_vector(b)}")
    end

    def analyze(text)
      matrices = extract_matrices(text)
      raise ArgumentError, "Não reconheci o pedido. Tente 'determinante de [[1, 2], [3, 4]]' ou 'resolva o sistema 2x + y = 5; x - y = 1'." if matrices.empty?

      matrix = matrices[0]
      parts = ["matriz #{matrix.size}×#{matrix[0].size}", "posto #{rank(matrix)}"]
      if matrix.size == matrix[0].size
        parts << "det = #{fmt(determinant(matrix))}"
        parts << "traço = #{fmt((0...matrix.size).sum { |i| matrix[i][i] })}"
      end
      build("Análise da matriz", text, matrix, parts.join(", "),
            ["Resumo rápido: peça determinante, inversa, transposta, posto ou autovalores para ir além."],
            latex: latex_matrix(matrix))
    end

    # ------------------------------------------------------ álgebra pura
    def determinant(matrix)
      square!(matrix, "determinante")
      return matrix[0][0] if matrix.size == 1
      return matrix[0][0] * matrix[1][1] - matrix[0][1] * matrix[1][0] if matrix.size == 2

      matrix[0].each_with_index.sum do |value, col|
        minor = matrix[1..].map { |row| row.each_with_index.reject { |_, j| j == col }.map(&:first) }
        (col.even? ? 1 : -1) * value * determinant(minor)
      end
    end

    def invert(matrix)
      n = matrix.size
      augmented = matrix.each_with_index.map do |row, i|
        row.dup + Array.new(n) { |j| i == j ? Rational(1) : Rational(0) }
      end
      gauss_jordan(augmented, n).map { |row| row[n..] }
    end

    def rank(matrix)
      reduced = gauss_jordan(matrix.map(&:dup), matrix[0].size)
      reduced.count { |row| row.any? { |v| !v.zero? } }
    end

    # Eliminação de Gauss-Jordan exata sobre as primeiras +pivot_columns+ colunas.
    def gauss_jordan(rows, pivot_columns)
      rows = rows.map(&:dup)
      pivot_row = 0
      (0...pivot_columns).each do |col|
        swap = (pivot_row...rows.size).find { |i| !rows[i][col].zero? }
        next unless swap

        rows[pivot_row], rows[swap] = rows[swap], rows[pivot_row]
        pivot = rows[pivot_row][col]
        rows[pivot_row] = rows[pivot_row].map { |v| v / pivot }
        rows.each_with_index do |row, i|
          next if i == pivot_row || row[col].zero?

          factor = row[col]
          rows[i] = row.each_with_index.map { |v, j| v - factor * rows[pivot_row][j] }
        end
        pivot_row += 1
        break if pivot_row >= rows.size
      end
      rows
    end

    # ------------------------------------------------------------ helpers
    def one_matrix(text)
      matrices = extract_matrices(text)
      raise ArgumentError, "Informe uma matriz, por exemplo [[1, 2], [3, 4]]." if matrices.empty?

      matrices[0]
    end

    def two_matrices(text)
      matrices = extract_matrices(text)
      raise ArgumentError, "Informe duas matrizes, por exemplo [[1, 2]] e [[3], [4]]." if matrices.size < 2

      matrices.first(2)
    end

    def one_vector(text)
      vectors = extract_vectors(text)
      raise ArgumentError, "Informe um vetor, por exemplo [3, 4]." if vectors.empty?

      vectors[0]
    end

    def two_vectors(text)
      vectors = extract_vectors(text)
      raise ArgumentError, "Informe dois vetores, por exemplo [1, 2] e [3, 4]." if vectors.size < 2
      raise ArgumentError, "Os vetores precisam ter o mesmo tamanho." unless vectors[0].size == vectors[1].size

      vectors.first(2)
    end

    def validate_matrix!(matrix)
      raise ArgumentError, "Matriz vazia." if matrix.empty? || matrix.any?(&:empty?)
      raise ArgumentError, "Todas as linhas da matriz precisam ter o mesmo tamanho." unless matrix.map(&:size).uniq.size == 1
    end

    def square!(matrix, operation)
      return if matrix.size == matrix[0].size

      raise ArgumentError, "#{operation.capitalize} pede uma matriz quadrada (veio #{matrix.size}×#{matrix[0].size})."
    end

    def fmt(value)
      return value.to_s unless value.is_a?(Rational)

      value.denominator == 1 ? value.numerator.to_s : "#{value.numerator}/#{value.denominator}"
    end

    def fmt_float(value)
      rounded = value.round(10)
      rounded == rounded.truncate ? rounded.truncate.to_s : rounded.to_s
    end

    def fmt_matrix(matrix)
      "[#{matrix.map { |row| "[#{row.map { |v| fmt(v) }.join(', ')}]" }.join(', ')}]"
    end

    def fmt_vector(vector)
      "[#{vector.map { |v| fmt(v) }.join(', ')}]"
    end

    def latex_matrix(matrix)
      rows = matrix.map { |row| row.map { |v| latex_number(v) }.join(" & ") }.join(" \\\\ ")
      "\\begin{bmatrix} #{rows} \\end{bmatrix}"
    end

    def latex_number(value)
      return fmt(value) unless value.is_a?(Rational) && value.denominator != 1

      sign = value.negative? ? "-" : ""
      "#{sign}\\frac{#{value.numerator.abs}}{#{value.denominator}}"
    end

    def build(operation, prompt, matrix, result, steps, latex:, expression: nil)
      Result.new(operation: operation, prompt: prompt,
                 expression: expression || fmt_matrix(matrix),
                 result: result, latex: latex, steps: steps)
    end

    def build_vector(operation, prompt, vector, result, steps, expression: nil)
      Result.new(operation: operation, prompt: prompt,
                 expression: expression || fmt_vector(vector),
                 result: result, latex: result, steps: steps)
    end
  end
end
