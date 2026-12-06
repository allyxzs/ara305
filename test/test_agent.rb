# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/ara305"

class TestAra305 < Minitest::Test
  def setup
    @agent = Ara305::Agent.new
  end

  def test_determinante_2x2
    assert_equal "-2", @agent.solve("determinante de [[1, 2], [3, 4]]").result
  end

  def test_determinante_estilo_matlab
    assert_equal "-2", @agent.solve("determinante de [1 2; 3 4]").result
  end

  def test_inversa_exata_em_fracoes
    assert_equal "[[3/5, -7/10], [-1/5, 2/5]]",
                 @agent.solve("inversa de [[4, 7], [2, 6]]").result
  end

  def test_matriz_singular_nao_tem_inversa
    assert_raises(ArgumentError) { @agent.solve("inversa de [[1, 2], [2, 4]]") }
  end

  def test_transposta
    assert_equal "[[1, 4], [2, 5], [3, 6]]",
                 @agent.solve("transposta de [[1, 2, 3], [4, 5, 6]]").result
  end

  def test_produto_de_matrizes
    assert_equal "[[11]]", @agent.solve("multiplique [[1, 2]] por [[3], [4]]").result
  end

  def test_soma_de_matrizes
    assert_equal "[[5, 7], [9, 11]]",
                 @agent.solve("some [[1, 2], [3, 4]] com [[4, 5], [6, 7]]").result
  end

  def test_sistema_linear
    assert_equal "x = 2, y = 1",
                 @agent.solve("resolva o sistema 2x + y = 5; x - y = 1").result
  end

  def test_autovalores
    assert_equal "λ = 3, λ = 1", @agent.solve("autovalores de [[2, 1], [1, 2]]").result
  end

  def test_posto_e_traco
    assert_equal "1", @agent.solve("posto de [[1, 2], [2, 4]]").result
    assert_equal "5", @agent.solve("traço de [[1, 2], [3, 4]]").result
  end

  def test_vetores
    assert_equal "11", @agent.solve("produto escalar de [1, 2] e [3, 4]").result
    assert_equal "[0, 0, 1]", @agent.solve("produto vetorial de [1, 0, 0] e [0, 1, 0]").result
    assert_equal "5", @agent.solve("norma do vetor [3, 4]").result
    assert_equal "90°", @agent.solve("ângulo entre [1, 0] e [0, 1]").result
  end

  def test_resposta_tem_passos_e_latex
    result = @agent.solve("determinante de [[1, 2], [3, 4]]")
    refute_empty result.steps
    assert_includes result.latex, "\\det"
  end
end
