# frozen_string_literal: true

require "json"
require "optparse"

module Ara305
  # Interface de linha de comando do ARA 305.
  class CLI
    BANNER = <<~TEXT

        ___    ____  ___       _____ ____  ______
       /   |  / __ \\/   |     |__  // __ \\/ ____/
      / /| | / /_/ / /| |      /_ </ / / /___ \\
     / ___ |/ _, _/ ___ |    ___/ / /_/ /___/ /
    /_/  |_/_/ |_/_/  |_|   /____/\\____//____/
            álgebra linear em Ruby
    TEXT

    EXAMPLES = [
      "determinante de [[1, 2], [3, 4]]",
      "inversa de [[4, 7], [2, 6]]",
      "transposta de [[1, 2, 3], [4, 5, 6]]",
      "multiplique [[1, 2]] por [[3], [4]]",
      "resolva o sistema 2x + y = 5; x - y = 1",
      "autovalores de [[2, 1], [1, 2]]",
      "produto escalar de [1, 2] e [3, 4]",
      "norma do vetor [3, 4]"
    ].freeze

    def self.run(argv, out: $stdout, err: $stderr)
      options = { json: false, latex: false, serve: false, port: 3050 }
      parser = OptionParser.new do |opts|
        opts.banner = "Uso: ara305 [opções] \"pedido\""
        opts.on("--json", "Resposta em JSON") { options[:json] = true }
        opts.on("--latex", "Mostra só o LaTeX do resultado") { options[:latex] = true }
        opts.on("--serve", "Sobe a interface web local") { options[:serve] = true }
        opts.on("--port PORTA", Integer, "Porta da interface web") { |port| options[:port] = port }
        opts.on("--version", "Mostra a versão") do
          out.puts "ARA 305 #{VERSION}"
          return 0
        end
        opts.on("-h", "--help", "Mostra esta ajuda") do
          out.puts opts
          return 0
        end
      end
      prompt = parser.parse(argv).join(" ")

      if options[:serve]
        Web.serve(port: options[:port], out: out)
        return 0
      end

      agent = Agent.new
      return answer(agent, prompt, options, out, err) unless prompt.empty?

      out.puts BANNER
      out.puts "Exemplos:"
      EXAMPLES.each { |example| out.puts "  • #{example}" }
      out.puts "\nDigite 'sair' para encerrar.\n\n"
      loop do
        out.print "ARA 305 › "
        line = $stdin.gets
        break if line.nil?

        line = line.strip
        break if %w[sair exit quit].include?(line.downcase)
        next if line.empty?

        answer(agent, line, options, out, err)
        out.puts
      end
      0
    end

    def self.answer(agent, prompt, options, out, err)
      result = agent.solve(prompt)
      if options[:json]
        out.puts JSON.pretty_generate(result.to_h)
      elsif options[:latex]
        out.puts result.latex
      else
        out.puts result.render
      end
      0
    rescue ArgumentError => e
      err.puts "Não consegui resolver isso: #{e.message}"
      1
    end
  end
end
