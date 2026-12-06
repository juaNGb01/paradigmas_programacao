# Jogo da Velha em Prolog (com IA MiniMax)

Trabalho prático desenvolvido para a disciplina de **Paradigmas de Programação** do curso de **Engenharia de Software** da **UTFPR – Campus Dois Vizinhos** (Prof. Teruo M. Maruyama).

O projeto implementa um **Jogo da Velha (3×3)** completo em **SWI-Prolog**, incluindo interface interativa via terminal, validação de entradas, saída controlada e o **bônus de Inteligência Artificial utilizando o algoritmo MiniMax**.

---

## Funcionalidades

- **3 modos de jogo:**
  1. Dois jogadores (`X` vs `O`)
  2. Jogador (`X`) contra IA (`O`)
  3. IA (`X`) contra Jogador (`O`)
- **Validação completa de jogadas:** verifica coordenadas fora do intervalo `1..3`, casas já ocupadas e entradas com erro de sintaxe (`catch/3`) sem interromper o jogo.
- **Saída controlada:** permite encerrar a partida a qualquer momento digitando `-1, -1.`.
- **IA invencível (MiniMax):** avalia a árvore de possibilidades até os estados finais, priorizando vitórias mais rápidas e adiando ao máximo possíveis derrotas (`±1 ± N * 0.01`, onde `N` é o número de casas vazias restantes).

---

## Pré-requisitos e Execução

### Ambiente necessário
- **SWI-Prolog** (`swipl`) instalado e configurado no `PATH` do sistema.

### Como rodar
1. Abra o terminal na pasta do projeto e carregue o arquivo no SWI-Prolog:
   ```bash
   swipl jogo_da_velha.pl
   ```
2. No prompt interativo do Prolog (`?-`), inicie o jogo:
   ```prolog
   iniciar.
   ```
3. Ao final de uma partida, o programa retorna ao prompt `?-`:
   - Para jogar novamente, digite `iniciar.`
   - Para sair do SWI-Prolog, digite `halt.`

> **Importante:** No Prolog, toda entrada lida pelo teclado precisa terminar com **ponto final (`.`)** antes de pressionar **Enter** (ex.: `2.` no menu, `2, 2.` para jogar no centro ou `-1, -1.` para sair).

---

## Como Jogar

O tabuleiro é representado internamente por uma lista de 9 elementos, onde:
- `0` = casa vazia (` `)
- `1` = Jogador 1 (`X`)
- `2` = Jogador 2 (`O`)

As jogadas são informadas no formato **`Linha, Coluna.`** (valores de `1` a `3`):

```text
     1   2   3
 1     |   |  
    ---+---+---
 2     | X |  
    ---+---+---
 3     |   | O
```

- Exemplo: digitar `2, 2.` coloca a peça na linha 2, coluna 2 (centro do tabuleiro, índice 5 da lista).

---

## Estrutura do Código (`jogo_da_velha.pl`)

O código-fonte está organizado em **7 seções**:

1. **Fatos:** `tabuleiro/1`, `posicao/3`, `linha_vitoria/3`, `simbolo/2` e o predicado dinâmico `:- dynamic ia/1.`
2. **Início do Jogo e Menu:** `iniciar/0`, `escolher_modo/0` e `configurar_modo/1`
3. **Exibição do Tabuleiro:** `exibir_tabuleiro/1` e `exibir_linhas/2`
4. **Regras do Jogo:** `vencedor/2`, `empate/1`, `casa_vazia/2`, `jogada_valida/3`, `jogar/5`, `substituir/4` e `proximo_jogador/2`
5. **Leitura de Dados:** `ler_termo/1` (com tratamento de exceções via `catch/3`)
6. **Fluxo Principal:** `rodar/3` e `tratar_entrada/4`
7. **Bônus – IA MiniMax:** `melhor_jogada/3`, `maior_par/2`, `minimax/4` e `contar_vazias/2`

---

## Conceitos de Paradigmas Aplicados

- **Programação Lógica / Declarativa:** modelagem do domínio por fatos (`posicao/3`, `linha_vitoria/3`) e regras em vez de laços imperativos.
- **Unificação e Backtracking:** em `vencedor/2`, o Prolog testa automaticamente as 8 combinações de vitória e unifica a mesma variável `Jog` nas três posições.
- **Negação por Falha (`\+`):** usada em `empate/1` para garantir que não há casas vazias (`\+ member(0, Tab)`) e que ninguém venceu (`\+ vencedor(Tab, _)`).
- **Recursão e Imutabilidade:** sem mutação de arrays; `substituir/4` constrói uma nova lista `NovoTab` a cada jogada (permitindo também que a IA simule jogadas sem alterar o tabuleiro real).
- **Controle de Fluxo com Corte (`!`) e Base Dinâmica:** uso de `!` para evitar backtracking indesejado nas cláusulas de `rodar/3` e `minimax/4`, e uso de `assertz/1` e `retractall/1` para configurar o fato dinâmico `ia/1`.
- **Meta-programação e Estilo Funcional:** uso de `findall/3` para coletar todas as ramificações do MiniMax e `include(==(0), Tab, Vazias)` para filtrar casas vazias.

---

## Arquivos do Repositório

- [`jogo_da_velha.pl`](jogo_da_velha.pl) — Código-fonte completo em SWI-Prolog.
- [`paradigma_trabalho_2026_2.pdf`](paradigma_trabalho_2026_2.pdf) — Enunciado do trabalho prático.
- [`roteiro_apresentacao_3_pessoas.docx`](roteiro_apresentacao_3_pessoas.docx) / [`roteiro_apresentacao_3_pessoas.pdf`](roteiro_apresentacao_3_pessoas.pdf) — Roteiro de apresentação dividido para 3 integrantes.
- [`prompt_slides.md`](prompt_slides.md) — Prompt base para geração dos slides de apoio.
