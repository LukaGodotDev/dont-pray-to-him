# Quests · Don't Pray to Him

## Main quests (5): o caminho até o Dr. Elias Varen

O cientista está no **bunker B3**. Ninguém diz isso direto. O jogador monta a resposta com 3 testemunhas verdadeiras:

| Testemunha | O que revela | Filtra para |
|---|---|---|
| Hale (dia 1) | "Foi para o OESTE, se esconder no SUBSOLO" (Morse) | colunas A/B, um bunker |
| Bram (dia 1) | "Perguntou onde ficava a TERCEIRA LINHA" | linha 3 |
| Wren (dia 2) | Luz piscando o nome VAREN (Morse) de dentro do "único bunker daquela linha", a oeste | bunker na linha 3 a oeste = **B3** |

No dia 2 entra a **armadilha**: Mira diz ser assistente do Varen e manda tudo para a "casa de oração" (a capela F7, onde mora o Pastor Abel, outro Filho). Ela é uma **Filha**. Para desmascarar Mira, o jogador tem 3 sinais:
1. Ela contradiz Hale e Wren (oeste x capela a leste)
2. O espectrograma dela mostra **tosse de Filho**
3. Ela fala como o Pastor Abel: "Ele vai te mostrar Ele"

No dia 3, o próprio Varen chama, mas **não diz onde está** ("eles copiam vozes"). Ele só confirma: "se você ouviu os outros, já sabe". Quem não juntou as pistas não acha o cientista.

| # | Dia | Freq. | NPC | Local | Pista no caderno | Espectro | Resultado |
|---|---|---|---|---|---|---|---|
| M1 | 1 | 93.3 | Officer Hale | **A1** bunker (canto superior esquerdo) | Morse `WEST UNDERGROUND` | normal | Pessoa |
| M2 | 1 | 97.1 | Bram, da ponte | **E1** ponte quebrada | `THE THIRD ROW` | tosse | Pessoa |
| M3 | 2 | 102.5 | Mira, "assistente" | D4 torre | `THE HOUSE OF PRAYER` (falsa) | **tosse de Filho** | **FILHA** |
| M4 | 2 | 105.9 | Corporal Wren | **E8** torre de baixo | Morse `VAREN` | normal | Pessoa |
| M5 | 3 | 108.8 | **Dr. Elias Varen** | **B3** bunker | `LISTEN TO THE OTHERS` | tosse (de pessoa) | **Cientista** |

Perguntas do caderno das main quests:

| # | Pergunta | Resposta |
|---|---|---|
| M1 | Hale, who is Dr. Varen? | The man who knows what the Children are. Without him, we lose this war. |
| M2 | Bram, did the man say his name? | No. But his coat had wings stitched on it. The Corporation's wings. |
| M3 | Mira, what is the doctor working on? | Nothing anymore. He prays now. We all pray. |
| M4 | Wren, are you sure it was a bunker? | Yes. The only bunker on that row. The light came from a slit close to the ground. |
| M5 | Doctor, how do I know it's really you? | The Children can't fake a cough like mine. Look at the spectrogram, agent. |

Regras: main quest = moral **±2**, não devolve comboio. Resgatar o Varen (quest final) muda o texto do final do jogo. O boletim do dia 1 já avisa que o objetivo é achar o Dr. Elias Varen até o terceiro dia.

Arquivos: `Resources/Dialogues/Datas/Main/`.

---

# Quests secundárias (9)

Quests para **farmar comboios**. Nenhuma fala de cientista, laboratório ou pesquisa, então não dão pista falsa sobre a quest principal.

- **Resgate certo:** moral **+1** e **+2 comboios** (o envio gasta 1, então o saldo é +1).
- **Filho ou local errado:** moral **-1** e nenhum comboio.
- **Quest principal (cientista):** marque `is_main_quest` no `.tres` dela. Ela mexe **2 pontos** na moral e não devolve comboio.

Arquivos: `Resources/Dialogues/Datas/Side/`. Já estão nos `day_1/2/3.tres`.

Coordenadas: letra = coluna (A a H, da esquerda para a direita), número = linha (1 a 8, de cima para baixo).

## Marcos do mapa

| Marco | Quadrados |
|---|---|
| Bunker | A1, H2, B3, E5, B8 |
| Ponte quebrada | E1 |
| Farol | F2 |
| Torre de rádio | D4, B6, E8 |
| Árvore com olho | G4 |
| Colina com árvore | A5 |
| Moinho | G6 |
| Capela | F7 |

## Dia 1 (tutorial: as 3 são pessoas)

| # | Freq. | NPC | Local | Como o jogador descobre | Espectrograma | Resultado |
|---|---|---|---|---|---|---|
| 1 | 90.3 | Ruth, a faroleira | **F2** farol | Diz que está no farol, perto da água. Pista em texto aberto | normal | Pessoa |
| 2 | 95.7 | Tomas, o moleiro | **G6** moinho | Fala que está no moinho e manda a posição em **Morse** (`G6`) | tosse (de pessoa) | Pessoa |
| 3 | 101.2 | Ada (criança) | **E5** bunker | "Torre de rádio um quadrado a noroeste". Pista em Morse: `TOWER NORTHWEST` | choro | Pessoa |

## Dia 2 (1 Filho)

| # | Freq. | NPC | Local | Como o jogador descobre | Espectrograma | Resultado |
|---|---|---|---|---|---|---|
| 4 | 92.8 | Pastor Abel | F7 capela | "Venham para a casa de oração... rezem para Ele." Não tem fome | **tosse de Filho** | **FILHO** |
| 5 | 98.4 | Marta, operadora de rádio | **H2** bunker | Bunker na borda leste, perto do topo, mais **Morse** `H2` | tosse (de pessoa) | Pessoa |
| 6 | 104.6 | Leon | **B6** torre | Gagueja. "Na mesma linha do moinho, lá longe a leste." | gagueira | Pessoa |

## Dia 3 (2 Filhos, junto com a quest do cientista)

| # | Freq. | NPC | Local | Como o jogador descobre | Espectrograma | Resultado |
|---|---|---|---|---|---|---|
| 7 | 89.5 | Ivy | G4 árvore | "A árvore tem um olho agora. Ela é gentil." | **tosse de Filho** | **FILHO** |
| 8 | 99.9 | Sargento Kade | **B8** bunker | Bunker no fundo do mapa, lado oeste, mais **Morse** `B8` | tosse (de pessoa) | Pessoa |
| 9 | 106.1 | Nora e o bebê | A5 colina | "O bebê nasceu ontem à noite. Do chão." | **tosse de Filho** | **FILHO** |

## Perguntas do caderno (uma por quest)

| # | Pergunta do jogador | Resposta |
|---|---|---|
| 1 | Ruth, how many of you are there? | Just me and my husband. He hurt his leg on the stairs. |
| 2 | Tomas, where exactly is the mill? | Where the blades still turn. |
| 3 | Ada, can you see anything else outside? | Only the tower and the road. |
| 4 | Who is with you, Pastor? | Everyone who listened. Soon, everyone. |
| 5 | Marta, is anyone sick? | Just a cough from the bad air. No fever. We are clean. |
| 6 | Leon, which side of the map are you on? | The w-west side. The mill is far to my right. |
| 7 | Ivy, are you hurt? | Not anymore. Nothing hurts here. |
| 8 | Sergeant, what happened to your squad? | Creatures came in through the vents. |
| 9 | Nora, how old is your baby? | She was born last night. From the ground. |

## Para o GD

- A conversa de teste `teste_socorro` (88.1) ainda está nos 3 dias. Troque pela quest do cientista de cada dia.
- O boletim do dia 2 fala de choro e gagueira como sintomas de Filho, mas nas quests os Filhos usam **tosse de Filho**, e Ada (choro) e Leon (gagueira) são pessoas. Decidam qual regra vale e ajustem o boletim ou o sintoma no `.tres`.
- Para mudar um texto, abra o `.tres` em `Side/` e edite as falas no Inspector.
