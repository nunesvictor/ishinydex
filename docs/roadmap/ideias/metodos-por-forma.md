# Métodos de caça por forma e jogo, e o guia da forma (estimativa)

Issues: [backend#153](https://github.com/nunesvictor/ishinydex-backend/issues/153) → [frontend#476](https://github.com/nunesvictor/ishinydex-frontend/issues/476). Sem versão; ver [backlog](../backlog.md). Estimativa de 2026-12-30.

## O problema
Hoje o app valida o método só pelo jogo (`shinyMethods.versions`).
- Qualquer Pokémon de Ultra Sun/Moon aceita a SOS Chain, mesmo um fóssil, que só sai revivendo o fóssil.
- O usuário quer ir à forma e já saber como caçá-la em cada jogo: um guia por forma, e não por espécie.

## O que a PokéAPI tem (`pokemon/{id}/encounters`, conferido em 2026-12-30)
- **66 métodos de encontro:** `walk`, `surf`, varas de pesca, `gift`, `static`, `sos`, `horde`, `max-raid`, `dynamax-adventure`, `overworld`, `wanderer` e outros. Eles se mapeiam nos nossos 18 `shinyMethods`:
  - `sos` → SOS Chain;
  - `gift` e `static` → soft reset;
  - `horde` → hordas;
  - `walk` → encontro aleatório;
  - `max-raid` e `dynamax-adventure` → os do Sword/Shield.
- **Cobertura:** dos 1.025 Pokémon, cerca de 13.300 combinações (forma, jogo, método) e 39 mil (forma, local, jogo). As formas regionais também têm dados (Alola: sim).
  - **Bem cobertos:** Red/Blue até Ultra Sun/Moon, Sword/Shield com as DLCs e Colosseum/XD. Exemplos: USUM ~360 Pokémon, X/Y ~350, SwSh ~350, Crown Tundra ~380.
  - **Fracos:** ORAS (146), Let's Go (117).
  - **Ausentes:** Scarlet/Violet, Legends: Arceus, BDSP e Legends: Z-A.
- **Exemplo, Omanyte:** `gift` em todos os jogos em que é fóssil (o soft reset do fóssil) e encontros soltos só nas DLCs do Sword. A SOS Chain não aparece, então sairia barrada.
- **O que não vem dela:** ovo e Masuda (saem dos grupos de ovo, que o catálogo já tem); Poké Radar, Friend Safari, DexNav e Ultra Wormhole (listas curtas, curadoria); surtos e Tera Raid do SV.

## Tamanho
- **O catálogo hoje:** 1,68 MB (188 KB com gzip).
- **Só os métodos por forma e jogo:** um mapa `forma → jogo → [métodos]` com ~10 a 15 mil pares, depois de juntar os métodos equivalentes. Fica em +150 a 250 KB no `catalog.json` (+10 a 15%), ou uns +30 KB com gzip. Pode ir no catálogo principal.
- **Os locais (o guia completo, com rota e área):** uns 39 mil pares com nomes, ~1 MB. Vai num arquivo à parte, carregado só ao abrir o guia, como os golpes (`movesFile`).
- **O arquivo de dados do usuário não muda:** isso é catálogo (dado de referência). Não pega carona no schema 11 da v2.36.0.

## Esforço (fases)
1. **Backend, métodos dos jogos cobertos (médio):**
   - importar os encontros do `api-data` no `exportcatalog`, como os golpes;
   - a tabela de equivalência dos 66 métodos para os nossos;
   - ovo e Masuda pelos grupos de ovo, e o resto por curadoria curta;
   - jogo sem dado = libera tudo, como hoje.
2. **Frontend, o filtro e o guia (médio):**
   - o "Começar caçada" e a edição mostram só os métodos da forma naquele jogo;
   - a forma ganha uma seção "Como caçar" por jogo, com os métodos e as odds de cada um (as odds já existem).
3. **Curadoria dos jogos sem dados (grande):** SV, Legends: Arceus, BDSP e Z-A, ~1.400 pares (forma, jogo).
   - Por script a partir da Bulbapedia, conferido antes de entrar, como a #137.
   - Pode sair por jogo, um de cada vez.
4. **Os locais no guia (médio):** o arquivo à parte e a lista de rotas e áreas por jogo. Os jogos sem dados dependem da fase 3.

Com as fases 1 e 2, o problema da SOS Chain no fóssil acaba nos jogos até a Gen 8, e o guia já existe nesses jogos. As fases 3 e 4 completam os jogos novos e os locais.
