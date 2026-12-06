# frozen_string_literal: true

require_relative "lib/ara305"

Gem::Specification.new do |spec|
  spec.name = "ara305"
  spec.version = Ara305::VERSION
  spec.authors = ["allyxzs"]
  spec.summary = "ARA 305 — agente especializado em álgebra linear"
  spec.description = "Matrizes, vetores e sistemas lineares em Ruby, " \
                     "com pedidos em português e explicação passo a passo."
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.0"
  spec.files = Dir["lib/**/*.rb", "bin/*", "README.md", "LICENSE"]
  spec.bindir = "bin"
  spec.executables = ["ara305"]
  spec.require_paths = ["lib"]
end
