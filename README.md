<div align="center">

<img src="assets/logo.png" alt="Logo do ARA 305" width="190">

# ARA 305

### Um agente com uma função específica: **álgebra linear em Ruby**, passo a passo.

[![Ruby](https://img.shields.io/badge/Ruby-3.0%2B-CC342D?style=for-the-badge&logo=ruby&logoColor=white)](https://www.ruby-lang.org/)
[![Dependências](https://img.shields.io/badge/depend%C3%AAncias-zero-ff2e63?style=for-the-badge)](#instala%C3%A7%C3%A3o)
[![Licença](https://img.shields.io/badge/licen%C3%A7a-MIT-9d4edd?style=for-the-badge)](LICENSE)
[![Status](https://img.shields.io/badge/status-v0.1.0-ffb347?style=for-the-badge)](#roadmap)

**Matrizes · Vetores · Sistemas lineares · Autovalores**

Projeto de **allyxzs**

<img src="assets/banner.png" alt="Banner do ARA 305" width="100%">

</div>

---

## ◆ O que é o ARA 305?

O **ARA 305** é um agente em **Ruby puro** — zero gems, só biblioteca
padrão — especializado em uma única área da matemática: **álgebra
linear**. Ele entende pedidos em português, resolve com **aritmética
exata** (frações `Rational`, sem arredondamento silencioso) e explica o
caminho até a resposta.

```text
Você:  inversa de [[4, 7], [2, 6]]
ARA:   [[3/5, -7/10], [-1/5, 2/5]]
       1. Confirmo que det = 10 ≠ 0, logo a inversa existe.
       2. Aplico Gauss-Jordan em [A | I] até obter [I | A⁻¹].
```

Ele funciona de quatro formas, a partir do mesmo núcleo:

| Interface | Para quem | Como abrir |
|---|---|---|
| 🖥️ **CLI** | terminal e automação | `ara305 "determinante de [[1, 2], [3, 4]]"` |
| 💬 **Conversa** | estudar sem sair do terminal | `ara305` |
| 🌐 **Web local** | uso visual, com exemplos clicáveis | `ara305 --serve` |
| 💎 **Biblioteca/gem** | embutir em outro projeto Ruby | `require "ara305"` |

---

## 🎬 Demonstração

<div align="center">
  <img src="assets/demo.gif" alt="GIF demonstrativo do ARA 305 calculando uma matriz inversa" width="760">
  <br>
  <sub>O ARA 305 calculando <code>inversa de [[4, 7], [2, 6]]</code>, com resultado exato em frações.</sub>
</div>

---

## 📸 Prints

### Interface web

![Interface web do ARA 305](assets/screenshot-web.png)

### Linha de comando

![CLI do ARA 305](assets/screenshot-cli.png)

### Transformação linear e autovalores

![Transformação do quadrado unitário por A = [[2, 1], [1, 2]]](assets/screenshot-matrix.png)

> A matriz `[[2, 1], [1, 2]]` estica o quadrado unitário ao longo da
> direção `(1, 1)` — é o autovalor `λ = 3` em ação.

---

## 🧮 O que ele sabe resolver

| Operação | Exemplo de pedido | Resultado |
|---|---|---|
| Determinante | `determinante de [[1, 2], [3, 4]]` | `-2` |
| Matriz inversa | `inversa de [[4, 7], [2, 6]]` | `[[3/5, -7/10], [-1/5, 2/5]]` |
| Transposta | `transposta de [[1, 2, 3], [4, 5, 6]]` | `[[1, 4], [2, 5], [3, 6]]` |
| Produto de matrizes | `multiplique [[1, 2]] por [[3], [4]]` | `[[11]]` |
| Produto por escalar | `multiplique [[1, 2], [3, 4]] por 3` | `[[3, 6], [9, 12]]` |
| Soma de matrizes | `some [[1, 2]] com [[3, 4]]` | `[[4, 6]]` |
| Sistema linear | `resolva o sistema 2x + y = 5; x - y = 1` | `x = 2, y = 1` |
| Autovalores (2×2) | `autovalores de [[2, 1], [1, 2]]` | `λ = 3, λ = 1` |
| Posto (rank) | `posto de [[1, 2], [2, 4]]` | `1` |
| Traço | `traço de [[1, 2], [3, 4]]` | `5` |
| Produto escalar | `produto escalar de [1, 2] e [3, 4]` | `11` |
| Produto vetorial | `produto vetorial de [1, 0, 0] e [0, 1, 0]` | `[0, 0, 1]` |
| Norma | `norma do vetor [3, 4]` | `5` |
| Ângulo entre vetores | `ângulo entre [1, 0] e [0, 1]` | `90°` |
| Análise rápida | `[[1, 2], [3, 4]]` | `matriz 2×2, posto 2, det = -2, traço = 5` |

### Notação aceita

- Matrizes como `[[1, 2], [3, 4]]` ou no estilo `[1 2; 3 4]`;
- Vetores como `[3, 4]`;
- Números inteiros, decimais (`1.5`) e frações (`3/5`) — tudo vira
  `Rational` exato;
- Sistemas com variáveis `x`, `y`, `z`… separados por `;`.

Erros são explicados em português, sem stack trace: matriz singular,
dimensões incompatíveis e sistema sem solução única têm mensagens
próprias.

---

## 🚀 Instalação

Requer **Ruby 3.0+** e mais nada — nenhuma gem é necessária.

```bash
# 1. Clone o repositório (ou extraia o .zip dele)
git clone <url-do-repositorio>
cd ara-305

# 2. Rode direto, sem instalar
./bin/ara305 "determinante de [[1, 2], [3, 4]]"
```

Para instalar como gem (comando `ara305` disponível no sistema):

```bash
gem build ara305.gemspec
gem install ./ara305-0.1.0.gem
ara305 --version
```

---

## 💻 Uso

### Pergunta única

```bash
ara305 "inversa de [[4, 7], [2, 6]]"
```

```text
ARA 305 · Matriz inversa
  Entrada  : [[4, 7], [2, 6]]
  Resultado: [[3/5, -7/10], [-1/5, 2/5]]
  Passo a passo:
    1. Confirmo que det = 10 ≠ 0, logo a inversa existe.
    2. Aplico Gauss-Jordan em [A | I] até obter [I | A⁻¹].
  LaTeX    : \begin{bmatrix} 4 & 7 \\ 2 & 6 \end{bmatrix}^{-1} = ...
```

### Modo conversa

```bash
ara305
```

```text
ARA 305 › resolva o sistema 2x + y = 5; x - y = 1
ARA 305 · Sistema linear
  Resultado: x = 2, y = 1
```

### Saída em JSON ou LaTeX

```bash
ara305 --json "autovalores de [[2, 1], [1, 2]]"
ara305 --latex "determinante de [[1, 2], [3, 4]]"
# \det\begin{bmatrix} 1 & 2 \\ 3 & 4 \end{bmatrix} = -2
```

### Interface web

```bash
ara305 --serve            # http://127.0.0.1:3050
ara305 --serve --port 8080
```

O servidor web é escrito com `TCPServer` da biblioteca padrão: sem
framework, sem build, sem CDN — funciona offline.

### Como biblioteca

```ruby
require "ara305"

agent = Ara305::Agent.new
result = agent.solve("resolva o sistema 2x + y = 5; x - y = 1")

result.operation # => "Sistema linear"
result.result    # => "x = 2, y = 1"
result.steps     # => explicação passo a passo
result.latex     # => "x = 2,\\ y = 1"
result.to_h      # => hash pronto para JSON
```

Veja mais em [`examples/exemplos.rb`](examples/exemplos.rb).

---

## 🏗️ Como funciona

```mermaid
flowchart LR
    A["Pedido em português<br/>'inversa de [[4, 7], [2, 6]]'"] --> B["Parser<br/>matrizes, vetores e sistemas"]
    B --> C{"Intenção"}
    C --> D["Determinante / inversa"]
    C --> E["Gauss-Jordan exato"]
    C --> F["Autovalores"]
    C --> G["Vetores"]
    D & E & F & G --> H["Result<br/>resultado + passos + LaTeX"]
    H --> I["CLI"]
    H --> J["Web local"]
    H --> K["JSON / biblioteca"]
```

1. **Interpretação** — o agente identifica a operação pedida
   (*determinante*, *inversa*, *sistema*, *autovalores*…) e extrai as
   matrizes e vetores do texto.
2. **Aritmética exata** — cada número vira um `Rational` do Ruby;
   inversas e sistemas devolvem frações exatas, nunca `0.6000000001`.
3. **Gauss-Jordan** — um único motor de eliminação sustenta inversa,
   posto e sistemas lineares.
4. **Explicação** — cada resposta carrega os passos, o resultado e o
   LaTeX (`bmatrix`) no mesmo objeto `Result`, para todas as interfaces.

---

## 📁 Estrutura do projeto

```text
ara-305/
├── bin/
│   └── ara305               # executável
├── lib/
│   ├── ara305.rb            # entrada da biblioteca e versão
│   └── ara305/
│       ├── agent.rb         # o agente: parser, operações, Gauss-Jordan
│       ├── cli.rb           # terminal, modo conversa, JSON e LaTeX
│       └── web.rb           # interface web local (TCPServer) + /api/solve
├── assets/
│   ├── logo.png             # logo (PNG)
│   ├── logo.svg             # logo (vetor)
│   ├── banner.png           # banner do README
│   ├── demo.gif             # GIF demonstrativo
│   ├── screenshot-web.png
│   ├── screenshot-cli.png
│   └── screenshot-matrix.png
├── examples/
│   └── exemplos.rb
├── test/
│   └── test_agent.rb
├── tools/
│   └── generate_assets.py   # regenera logo, prints e GIF
├── ara305.gemspec
├── Gemfile
├── Rakefile
├── .ruby-version
├── CHANGELOG.md
├── LICENSE
└── README.md
```

---

## 🧪 Testes

```bash
ruby -Itest test/test_agent.rb
# ou, com Rake:
rake test
```

Os testes (Minitest, da biblioteca padrão) cobrem determinante nos dois
formatos de notação, inversa exata em frações, matriz singular,
transposta, produto e soma de matrizes, sistema linear, autovalores,
posto, traço, vetores e o formato da resposta (passos + LaTeX).

---

## 🎨 Assets

Logo, banner, prints e GIF são gerados por script — nada de arquivo
binário misterioso:

```bash
pip install pillow
python3 tools/generate_assets.py
```

> O gerador de assets usa Python/Pillow apenas como ferramenta de
> design. O ARA 305 em si é 100% Ruby.

---

## 🗺️ Roadmap

- [x] Determinante, inversa, transposta, posto, traço e autovalores 2×2
- [x] Sistemas lineares e vetores com aritmética exata
- [x] CLI, modo conversa, JSON, LaTeX e interface web local
- [x] Empacotamento como gem (`ara305.gemspec`)
- [ ] Autovalores e autovetores para matrizes maiores
- [ ] Decomposições LU, QR e Cholesky
- [ ] Mínimos quadrados e regressão linear
- [ ] Publicação no RubyGems

---

## 🤝 Contribuindo

1. Faça um fork e crie uma branch: `git checkout -b minha-melhoria`
2. Implemente e adicione testes em `test/`
3. Rode `ruby -Itest test/test_agent.rb`
4. Abra um pull request contando o que mudou e por quê

Novas operações são especialmente bem-vindas — o ARA 305 cresce
operação por operação, sempre com explicação passo a passo e
aritmética exata.

---

## 👤 Autor

<div align="center">

**allyxzs**

*ARA 305 — álgebra linear em Ruby, passo a passo.*

<img src="assets/logo.png" alt="ARA 305" width="90">

</div>

---

## 📄 Licença

Distribuído sob a licença [MIT](LICENSE). Use, estude, modifique e
compartilhe — mantendo o aviso de copyright.
