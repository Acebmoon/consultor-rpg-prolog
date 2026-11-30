# Consultor de RPG em Prolog

Trabalho A3 de Matemática Computacional Aplicada (UNIFACS).

A partida de RPG é jogada na mesa e o Prolog funciona como consultor: o jogador pergunta e o programa aconselha com base em fatos e regras.

## O que há no código

- **Fatos:** equipes, raças, classes, fraquezas, ataques e armamentos.
- **Regras:** aliados, inimigos, ataques eficazes, ameaças e alvos recomendados.
- **Conselhos:** respostas em texto, como a ficha de um personagem.

## Como rodar

1. Abra o [SWISH](https://swish.swi-prolog.org) e clique em **Program**.
2. Cole o conteúdo de `rpg_consultor.pl`.
3. Digite uma consulta por vez e clique em **Run!**

## Exemplos de consultas

```prolog
conselho(jade, lich).
alvo_recomendado(jade, X).
evitar(ace, X).
ataque_recomendado(jade, lich, 3, Ataque, Dado).
sem_resposta(Monstro).
ficha(bjorn).
```

## Equipe

- [Pedro (Ace)](https://github.com/Acebmoon)
- [Ícaro](https://github.com/Bakuu2020)
- [Elliot](https://github.com/elliotgoes)
- [Luana](https://github.com/Luanalaurenw)
- [Mariana](https://github.com/SrHqlio)
