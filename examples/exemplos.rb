# frozen_string_literal: true

# Exemplos de uso do ARA 305 como biblioteca.
# Rode da raiz do projeto:  ruby examples/exemplos.rb

require_relative "../lib/ara305"

agent = Ara305::Agent.new

[
  "determinante de [[1, 2], [3, 4]]",
  "inversa de [[4, 7], [2, 6]]",
  "resolva o sistema 2x + y = 5; x - y = 1",
  "autovalores de [[2, 1], [1, 2]]"
].each do |prompt|
  puts agent.solve(prompt).render
  puts
end
