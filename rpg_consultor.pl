% =============================================================
%  CONSULTOR DE RPG EM PROLOG
%
%  A partida é jogada na mesa, com dados de verdade.
%  O Prolog é o CONSULTOR: o jogador pergunta e ele aconselha.
%
%  Funciona no SWI-Prolog instalado e no SWISH (online).
%  Carregue o arquivo e digite as consultas depois do  ?-
%  Aperte ;  para ver a próxima resposta.
% =============================================================


% =============================================================
%  PARTE 1 - FATOS (o que sabemos do mundo)
%  Regras: minúsculo, sem acento, sem espaço, ponto no final.
% =============================================================

% equipe(Personagem, Equipe).
equipe(ace,    herois).
equipe(jade,   herois).
equipe(ellie,  herois).
equipe(bjorn,  herois).
equipe(goblin, monstros).
equipe(lich,   monstros).
equipe(dragao, monstros).

% raca(Personagem, Raca).
raca(ace,    elfo).
raca(jade,   unicornio).
raca(ellie,  humano).
raca(bjorn,  humano).
raca(goblin, goblin).
raca(lich,   morto_vivo).
raca(dragao, dragao).

% classe(Personagem, Classe).
classe(ace,    mago).
classe(jade,   princesa).
classe(ellie,  necromante).
classe(bjorn,  barbaro).
classe(goblin, ladino).
classe(lich,   necromante).
classe(dragao, fera).

% fraqueza(Personagem, TipoDeDano).
fraqueza(ace,    melee).
fraqueza(jade,   banho).
fraqueza(ellie,  divindade).
fraqueza(bjorn,  magia).
fraqueza(goblin, melee).
fraqueza(lich,   divindade).
fraqueza(dragao, gelo).

% ataque(Personagem, NomeDoAtaque, TipoDeDano, Dado, CustoDeMana).
% O Dado é o que o jogador rola na mesa.
ataque(ace,    bola_de_fogo,      magia,       d10, 5).
ataque(ace,    raio_arcano,       magia,       d6,  2).
ataque(jade,   luz_real,          divindade,   d8,  3).
ataque(jade,   chifrada,          magia,       d8,  2).
ataque(jade,   mordida,           melee,       d6,  0).
ataque(ellie,  toque_necrotico,   necromancia, d10, 3).
ataque(bjorn,  investida,         melee,       d10, 0).
ataque(bjorn,  golpe_de_escudo,   melee,       d6,  0).
ataque(goblin, adaga,             melee,       d6,  0).
ataque(goblin, flecha_envenenada, veneno,      d8,  0).
ataque(lich,   toque_necrotico,   necromancia, d10, 3).
ataque(dragao, sopro_de_fogo,     magia,       d12, 0).
ataque(dragao, garras,            melee,       d10, 0).

% armamento(Personagem, Arma).
armamento(jade,  chifre_magico).
armamento(bjorn, escudo).


% =============================================================
%  PARTE 2 - REGRAS SIMPLES
%  Uma regra tem a forma:  conclusao :- condicoes.
%  O  :-  lê-se "se"  e a vírgula lê-se "e".
% =============================================================

heroi(X)   :- equipe(X, herois).
monstro(X) :- equipe(X, monstros).

% Aliados: mesma equipe, pessoas diferentes.
aliado(A, B) :- equipe(A, E), equipe(B, E), A \= B.

% Inimigos: equipes diferentes.
inimigo(A, B) :- equipe(A, E1), equipe(B, E2), E1 \= E2.

mesma_raca(A, B)   :- raca(A, R),   raca(B, R),   A \= B.
mesma_classe(A, B) :- classe(A, C), classe(B, C), A \= B.

% Quem tem escudo é mais protegido.
protegido(X) :- armamento(X, escudo).


% =============================================================
%  PARTE 3 - REGRAS INTERMEDIÁRIAS
%  Aqui o Prolog começa a DEDUZIR coisas que não estão nos fatos.
% =============================================================

% O Ataque de A é eficaz contra B se o tipo dele é a fraqueza de B.
ataque_eficaz(A, B, Ataque) :-
    inimigo(A, B),
    ataque(A, Ataque, Tipo, _, _),
    fraqueza(B, Tipo).

% A tem vantagem sobre B se tem algum ataque eficaz contra B.
% (once = basta UM ataque eficaz; assim a resposta não se repete
%  quando A tem vários ataques do mesmo tipo.)
tem_vantagem(A, B) :- inimigo(A, B), once(ataque_eficaz(A, B, _)).

% X está ameaçado se algum inimigo tem vantagem sobre ele.
% (equipe(X, _) escolhe cada personagem; once evita repetir X
%  quando mais de um inimigo o ameaça.)
ameacado(X) :- equipe(X, _), once(tem_vantagem(_, X)).

% X é muito ameaçado se dois inimigos DIFERENTES têm vantagem sobre ele.
% (A @< B só obriga a ordem alfabética, para não repetir a resposta.)
muito_ameacado(X) :-
    tem_vantagem(A, X),
    tem_vantagem(B, X),
    A @< B.

% X pode ajudar Y se são aliados  OU  se têm a mesma raça.
% Duas regras com o mesmo nome significam "OU".
% (o \+ aliado só evita repetir quem já foi achado pela 1ª regra)
pode_ajudar(X, Y) :- aliado(X, Y).
pode_ajudar(X, Y) :- mesma_raca(X, Y), \+ aliado(X, Y).


% =============================================================
%  PARTE 4 - REGRAS DO CONSULTOR
%  São as perguntas que o jogador faz durante a partida.
% =============================================================

% ---- "Estou com X de mana. Que ataque eu uso contra esse inimigo?"
% Serve o ataque que é eficaz E que a mana atual paga.
% (Custo =< Mana compara os dois números.)
ataque_recomendado(Heroi, Alvo, ManaAtual, Ataque, Dado) :-
    ataque(Heroi, Ataque, Tipo, Dado, Custo),
    inimigo(Heroi, Alvo),
    fraqueza(Alvo, Tipo),
    Custo =< ManaAtual.

% ---- "Quem eu devo atacar?"
% Um alvo é bom se eu tenho vantagem sobre ele
% E ele NÃO tem vantagem sobre mim. (\+ lê-se "não")
alvo_recomendado(Heroi, Alvo) :-
    heroi(Heroi),
    monstro(Alvo),
    tem_vantagem(Heroi, Alvo),
    \+ tem_vantagem(Alvo, Heroi).

% ---- "Quem eu devo evitar?"
% Evite o inimigo que tem vantagem sobre você.
evitar(Heroi, Inimigo) :-
    heroi(Heroi),
    monstro(Inimigo),
    tem_vantagem(Inimigo, Heroi).

% ---- "Algum monstro está sem solução para o grupo?"
% Monstro que NENHUM herói consegue atacar na fraqueza.
sem_resposta(M) :- monstro(M), \+ ameacado(M).

% ---- "Quem do grupo pode proteger X?"
% Um herói protege X se tem vantagem sobre quem ameaça X.
protetor(Heroi, X) :-
    aliado(Heroi, X),
    tem_vantagem(Inimigo, X),
    tem_vantagem(Heroi, Inimigo).


% =============================================================
%  PARTE 5 - CONSELHOS ESCRITOS (respostas em frases)
%  format escreve na tela. ~w é o lugar onde entra cada valor
%  da lista, e ~n pula a linha.
%  Exemplo: format("Oi, ~w!~n", [jade])  escreve  Oi, jade!
% =============================================================

% ?- conselho(jade, lich).
% Mostra tudo que a Jade precisa saber para enfrentar o Lich.
conselho(Heroi, Alvo) :-
    heroi(Heroi),
    monstro(Alvo),
    format("--- Conselho para ~w contra ~w ---~n", [Heroi, Alvo]),
    dica_ataque(Heroi, Alvo),
    dica_alerta(Heroi, Alvo).

% Lista os ataques que pegam a fraqueza do alvo.
% (once: só confere SE existe algum; sem isso a frase se repetiria
%  para cada ataque eficaz.)
dica_ataque(Heroi, Alvo) :-
    once(ataque_eficaz(Heroi, Alvo, _)),
    fraqueza(Alvo, F),
    format("Ataques que pegam a fraqueza (~w):~n", [F]),
    forall(( ataque(Heroi, A, T, D, C), fraqueza(Alvo, T) ),
           format("  - ~w (rola ~w, custa ~w de mana)~n", [A, D, C])).
dica_ataque(Heroi, Alvo) :-
    \+ ataque_eficaz(Heroi, Alvo, _),
    fraqueza(Alvo, F),
    format("Nenhum ataque seu pega a fraqueza dele (~w).~n", [F]),
    format("Considere deixar esse inimigo para um aliado.~n").

% Avisa se o alvo é perigoso para o herói.
% O "!" quer dizer: já achei, não precisa procurar mais.
dica_alerta(Heroi, Alvo) :-
    tem_vantagem(Alvo, Heroi), !,
    fraqueza(Heroi, F),
    format("CUIDADO: ~w tem ataque que pega a sua fraqueza (~w).~n", [Alvo, F]).
dica_alerta(Heroi, Alvo) :-
    \+ tem_vantagem(Alvo, Heroi),
    format("Sem perigo especial: ~w não ataca a sua fraqueza.~n", [Alvo]).

% ?- ficha(jade).
ficha(P) :-
    equipe(P, E), raca(P, R), classe(P, C), fraqueza(P, F),
    format("===== ~w =====~n", [P]),
    format("Equipe: ~w~n", [E]),
    format("Raça: ~w~n", [R]),
    format("Classe: ~w~n", [C]),
    format("Fraqueza: ~w~n", [F]),
    format("Ataques:~n"),
    forall(ataque(P, A, T, D, Custo),
           format("  - ~w (~w, ~w, mana ~w)~n", [A, T, D, Custo])).


% =============================================================
%  PARTE 6 - CONSULTAS PARA USAR NA MESA E NA APRESENTAÇÃO
%  Digite depois do ?-   (aperte ; para ver mais respostas)
%  Nomes SEMPRE em minúsculo (jade, não Jade) e termine com ponto.
%
%  --- Perguntas do jogador durante a partida ---
%  ?- conselho(jade, lich).                   Resumo completo
%  ?- alvo_recomendado(jade, X).              Quem a Jade deve atacar?
%  ?- alvo_recomendado(H, goblin).            Quem deve enfrentar o Goblin?
%  ?- evitar(ace, X).                         Quem o Ace deve evitar?
%  ?- ataque_recomendado(jade, lich, 3, A, D).
%        Jade com 3 de mana contra o Lich: luz_real, rola d8
%  ?- ataque_recomendado(jade, lich, 2, A, D).
%        Jade com 2 de mana não paga a luz_real (resposta: false)
%  ?- ataque_recomendado(jade, goblin, 0, A, D).
%        Jade sem mana contra o Goblin: mordida, rola d6
%  ?- sem_resposta(M).                        Monstro sem solução?
%  ?- protetor(H, ace).                       Quem protege o Ace?
%  ?- ficha(bjorn).                           Ficha do personagem
%
%  --- Fatos e regras simples ---
%  ?- classe(ace, X).
%  ?- fraqueza(Quem, divindade).
%  ?- aliado(ace, X).
%  ?- inimigo(ace, X).
%  ?- mesma_raca(ellie, X).
%  ?- pode_ajudar(ellie, X).
%
%  --- Deduções ---
%  ?- ataque_eficaz(jade, lich, A).
%  ?- tem_vantagem(X, ace).
%  ?- ameacado(X).
%  ?- muito_ameacado(X).
%
%  --- Ideia para mostrar ao vivo ---
%  O Dragão é fraco contra gelo e ninguém tem ataque de gelo.
%  Rode  ?- sem_resposta(M).   (resposta: dragao)
%  Adicione, logo DEPOIS da última linha  ataque(dragao, garras, ...)
%  (junto com os outros ataques), a linha:
%      ataque(jade, raio_de_gelo, gelo, d8, 3).
%  Carregue de novo e rode  ?- sem_resposta(M).   (agora: false)
%  E também  ?- alvo_recomendado(jade, X).  (agora o dragao aparece!)
% =============================================================
