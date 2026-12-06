/* =====================================================================
   JOGO DA VELHA EM PROLOG  (com bonus: IA MiniMax)
   UTFPR - Dois Vizinhos | Engenharia de Software
   Paradigmas de Programacao - Prof. Teruo M. Maruyama

   Como executar (SWI-Prolog):
       swipl jogo_da_velha.pl
       ?- iniciar.

   Representacao do tabuleiro: lista com 9 elementos (linha a linha)
       0 = casa vazia | 1 = jogador 1 (X) | 2 = jogador 2 (O)
   Posicoes numeradas de 1 a 9:
        1 | 2 | 3
        4 | 5 | 6
        7 | 8 | 9
   Para jogar, digite  Linha, Coluna.   (ex: 2, 2.)  e ENTER.
   Para sair, digite  -1, -1.
   ===================================================================== */

:- use_module(library(lists)).

% ---------------------------------------------------------------------
% SECAO 1 - FATOS
% ---------------------------------------------------------------------

% Estado inicial do tabuleiro (exigido no enunciado).
tabuleiro([0,0,0,0,0,0,0,0,0]).

% posicao(Linha, Coluna, Pos): relaciona coordenadas (Linha,Coluna) com o
% indice Pos (1..9) da lista que representa o tabuleiro.
posicao(1, 1, 1).
posicao(1, 2, 2).
posicao(1, 3, 3).
posicao(2, 1, 4).
posicao(2, 2, 5).
posicao(2, 3, 6).
posicao(3, 1, 7).
posicao(3, 2, 8).
posicao(3, 3, 9).

% linha_vitoria(P1, P2, P3): todas as 8 combinacoes de vitoria
% (3 linhas, 3 colunas e 2 diagonais), em termos de posicoes.
linha_vitoria(1, 2, 3).
linha_vitoria(4, 5, 6).
linha_vitoria(7, 8, 9).
linha_vitoria(1, 4, 7).
linha_vitoria(2, 5, 8).
linha_vitoria(3, 6, 9).
linha_vitoria(1, 5, 9).
linha_vitoria(3, 5, 7).

% simbolo(Jogador, Char): peca exibida para cada jogador.
simbolo(0, ' ').
simbolo(1, 'X').
simbolo(2, 'O').

% ia(Jogador): fato dinamico; se existir, aquele jogador e controlado
% pela IA MiniMax.
:- dynamic ia/1.

% ---------------------------------------------------------------------
% SECAO 2 - INICIO DO JOGO E MENU
% ---------------------------------------------------------------------

% iniciar: ponto de entrada. Mostra o menu, configura o modo e roda o jogo.
iniciar :-
    prompt(_, ''),                        % remove o prompt "|:" do read/1
    retractall(ia(_)),
    nl, writeln('=== JOGO DA VELHA ==='),
    writeln('Jogador 1 = X | Jogador 2 = O'),
    writeln('Jogue digitando: Linha, Coluna.   (ex: 2, 2.)'),
    writeln('Para sair digite: -1, -1.'),
    escolher_modo,
    tabuleiro(Tab),
    exibir_tabuleiro(Tab),
    rodar(Tab, 1, _),
    retractall(ia(_)).

% escolher_modo: pergunta se o jogo e 2 jogadores ou contra a IA.
escolher_modo :-
    nl,
    writeln('Escolha o modo:'),
    writeln('  1 - Dois jogadores'),
    writeln('  2 - Jogador (X) contra IA (O)'),
    writeln('  3 - IA (X) contra Jogador (O)'),
    write('Opcao: '),
    ler_termo(Op),
    configurar_modo(Op).

configurar_modo(1) :- !.
configurar_modo(2) :- !, assertz(ia(2)).
configurar_modo(3) :- !, assertz(ia(1)).
configurar_modo(_) :-
    writeln('Opcao invalida! Escolha 1, 2 ou 3.'),
    escolher_modo.

% ---------------------------------------------------------------------
% SECAO 3 - EXIBICAO DO TABULEIRO
% ---------------------------------------------------------------------

% exibir_tabuleiro(+Tab): imprime o tabuleiro 3x3 com indices de coluna/linha.
exibir_tabuleiro(Tab) :-
    nl,
    writeln('     1   2   3'),
    exibir_linhas(1, Tab),
    nl.

% exibir_linhas(+L, +Tab): imprime as linhas L..3 (recursao).
exibir_linhas(4, _) :- !.
exibir_linhas(L, Tab) :-
    posicao(L, 1, P1), posicao(L, 2, P2), posicao(L, 3, P3),
    nth1(P1, Tab, V1), nth1(P2, Tab, V2), nth1(P3, Tab, V3),
    simbolo(V1, S1), simbolo(V2, S2), simbolo(V3, S3),
    format('  ~w   ~w | ~w | ~w~n', [L, S1, S2, S3]),
    ( L < 3 -> writeln('     ---+---+---') ; true ),
    L1 is L + 1,
    exibir_linhas(L1, Tab).

% ---------------------------------------------------------------------
% SECAO 4 - REGRAS DO JOGO (vencedor, empate, jogada)
% ---------------------------------------------------------------------

% vencedor(+Tab, -Jog): Jog (1 ou 2) possui tres pecas iguais em alguma
% das 8 linhas de vitoria.
vencedor(Tab, Jog) :-
    linha_vitoria(A, B, C),
    nth1(A, Tab, Jog),
    Jog \== 0,
    nth1(B, Tab, Jog),
    nth1(C, Tab, Jog).

% empate(+Tab): nao ha casas vazias e ninguem venceu.
empate(Tab) :-
    \+ member(0, Tab),
    \+ vencedor(Tab, _).

% casa_vazia(+Tab, +Pos): a posicao Pos esta livre.
casa_vazia(Tab, Pos) :-
    nth1(Pos, Tab, 0).

% jogada_valida(+Linha, +Coluna, +Tab): coordenadas dentro do tabuleiro
% e casa vazia.
jogada_valida(L, C, Tab) :-
    integer(L), integer(C),
    posicao(L, C, Pos),
    casa_vazia(Tab, Pos).

% jogar(+Linha, +Coluna, +Tab, +Jogador, -NovoTab): realiza a jogada valida
% e devolve o novo tabuleiro. Falha se a jogada for invalida.
jogar(L, C, Tab, Jogador, NovoTab) :-
    jogada_valida(L, C, Tab),
    posicao(L, C, Pos),
    substituir(Pos, Tab, Jogador, NovoTab).

% substituir(+Pos, +Lista, +Valor, -NovaLista): troca o elemento na posicao
% Pos (base 1) por Valor.
substituir(1, [_|T], V, [V|T]) :- !.
substituir(N, [H|T], V, [H|T1]) :-
    N > 1,
    N1 is N - 1,
    substituir(N1, T, V, T1).

% proximo_jogador(+Atual, -Proximo): alterna os turnos.
proximo_jogador(1, 2).
proximo_jogador(2, 1).

% ---------------------------------------------------------------------
% SECAO 5 - LEITURA DE DADOS
% ---------------------------------------------------------------------

% ler_termo(-T): le um termo Prolog do teclado. Se a entrada tiver erro
% de sintaxe, devolve 'invalido'; no fim do arquivo devolve 'fim'.
ler_termo(T) :-
    catch(read(T0), _, T0 = invalido),
    ( T0 == end_of_file -> T = fim ; T = T0 ).

% ---------------------------------------------------------------------
% SECAO 6 - FLUXO PRINCIPAL
% ---------------------------------------------------------------------

% rodar(+Tab, +Jogador, -NovoTab): controla todo o fluxo do jogo
% (fim de jogo, turno da IA, turno humano, validacao e troca de turno).
% NovoTab e o tabuleiro final da partida.

% Caso 1: alguem venceu -> informa e encerra.
rodar(Tab, _, Tab) :-
    vencedor(Tab, Jog), !,
    simbolo(Jog, S),
    format('Fim de jogo! O(A) jogador(a) ~w (~w) venceu!~n', [Jog, S]).

% Caso 2: empate -> informa e encerra.
rodar(Tab, _, Tab) :-
    empate(Tab), !,
    writeln('Fim de jogo! Empate (deu velha)!').

% Caso 3: turno da IA -> escolhe pela MiniMax.
rodar(Tab, Jogador, Final) :-
    ia(Jogador), !,
    writeln('IA esta pensando...'),
    melhor_jogada(Tab, Jogador, Pos),
    posicao(L, C, Pos),
    format('IA jogou na linha ~w, coluna ~w.~n', [L, C]),
    jogar(L, C, Tab, Jogador, NovoTab),
    exibir_tabuleiro(NovoTab),
    proximo_jogador(Jogador, Prox),
    rodar(NovoTab, Prox, Final).

% Caso 4: turno humano -> le a entrada e trata cada situacao.
rodar(Tab, Jogador, Final) :-
    simbolo(Jogador, S),
    format('Jogador ~w (~w), digite Linha, Coluna. (ou -1, -1. para sair): ', [Jogador, S]),
    ler_termo(Entrada),
    tratar_entrada(Entrada, Tab, Jogador, Final).

% tratar_entrada(+Entrada, +Tab, +Jogador, -Final): decide o que fazer
% com o que foi digitado.

% Sair do jogo (-1, -1 ou fim da entrada).
tratar_entrada((-1, -1), Tab, _, Tab) :- !,
    writeln('Jogo finalizado.').
tratar_entrada(fim, Tab, _, Tab) :- !,
    writeln('Jogo finalizado.').

% Jogada valida: atualiza tabuleiro e passa o turno.
tratar_entrada((L, C), Tab, Jogador, Final) :-
    jogar(L, C, Tab, Jogador, NovoTab), !,
    exibir_tabuleiro(NovoTab),
    proximo_jogador(Jogador, Prox),
    rodar(NovoTab, Prox, Final).

% Qualquer outra coisa: jogada invalida, pede de novo (mesmo jogador).
tratar_entrada(_, Tab, Jogador, Final) :-
    writeln('Jogada invalida! Use coordenadas de 1 a 3 em uma casa vazia, no formato Linha, Coluna.'),
    rodar(Tab, Jogador, Final).

% ---------------------------------------------------------------------
% SECAO 7 - BONUS: IA COM ALGORITMO MINIMAX
% ---------------------------------------------------------------------

% melhor_jogada(+Tab, +IA, -Pos): escolhe a posicao com maior valor
% MiniMax para o jogador IA (usa o 1o melhor em caso de empate).
melhor_jogada(Tab, IA, MelhorPos) :-
    findall(Valor-Pos,
            ( casa_vazia(Tab, Pos),
              substituir(Pos, Tab, IA, Tab1),
              proximo_jogador(IA, Adv),
              minimax(Tab1, Adv, IA, Valor) ),
            Pares),
    maior_par(Pares, _-MelhorPos).

% maior_par(+Pares, -Melhor): par Valor-Pos de maior valor (o primeiro
% encontrado vence os empates).
maior_par([P|Ps], Melhor) :-
    maior_par(Ps, P, Melhor).
maior_par([], M, M).
maior_par([V-P|Ps], V0-P0, Melhor) :-
    ( V > V0 -> maior_par(Ps, V-P, Melhor)
    ; maior_par(Ps, V0-P0, Melhor) ).

% minimax(+Tab, +Vez, +IA, -Valor): valor do tabuleiro do ponto de vista
% da IA, com 'Vez' sendo quem joga agora.
%   +1 = IA vence | -1 = adversario vence | 0 = empate
% A IA maximiza; o adversario minimiza. Para vencer mais rapido (e perder
% mais tarde) o valor e ajustado pela quantidade de casas vazias.
minimax(Tab, _, IA, Valor) :-
    vencedor(Tab, Jog), !,
    contar_vazias(Tab, N),
    ( Jog == IA -> Valor is 1 + N * 0.01 ; Valor is -1 - N * 0.01 ).
minimax(Tab, _, _, 0) :-
    \+ member(0, Tab), !.
minimax(Tab, Vez, IA, Valor) :-
    findall(V,
            ( casa_vazia(Tab, Pos),
              substituir(Pos, Tab, Vez, Tab1),
              proximo_jogador(Vez, Prox),
              minimax(Tab1, Prox, IA, V) ),
            Valores),
    ( Vez == IA -> max_list(Valores, Valor)    % IA maximiza
    ; min_list(Valores, Valor) ).              % adversario minimiza

% contar_vazias(+Tab, -N): quantidade de casas vazias.
contar_vazias(Tab, N) :-
    include(==(0), Tab, Vazias),
    length(Vazias, N).
