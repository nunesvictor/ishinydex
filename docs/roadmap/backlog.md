# Backlog (pool de ideias)

Tudo que queremos fazer e ainda não tem versão. Cada item tem uma issue na milestone **Backlog** do repositório onde o trabalho começa. Ao planejar uma versão, escolhemos itens daqui: a issue vai para a milestone da versão, o item sai desta lista e entra no plano `vX.Y.Z.md`.

Ideia nova entra aqui primeiro, com uma issue curta (o quê e por quê). Mock, detalhes e estimativa ficam para quando ela for escolhida; ideia já planejada guarda o plano em `ideias/`.

> **Para a próxima versão (decisão do usuário, 2026-12-24):** do pedido de 2026-12-24, o modo foco saiu na [v2.32.0](v2.32.0.md) (#473, #477, #478; o modo deitado, #474, foi deixado de lado). A #475 saiu na [v2.33.0](v2.33.0.md). Ainda entra numa próxima versão: [backend#153](https://github.com/nunesvictor/ishinydex-backend/issues/153) → [frontend#476](https://github.com/nunesvictor/ishinydex-frontend/issues/476). Lembrar o usuário ao começar o plano.

## Interface
| Ideia | Issue | Notas |
| --- | --- | --- |
| Dex 100% personalizado (temáticos: gatos, lendários, um tipo…) | [frontend#248](https://github.com/nunesvictor/ishinydex-frontend/issues/248) | **Depois da v2.13.0 (#34, pré-moldados).** Começar vazio, filtros na criação (categoria, tipo, geração) e "Editar formas" num dex existente. Decidir no mock o que acontece com as boxes ao inserir ou remover no meio, e com o espécime de uma forma removida (volta ao inventário). Mock antes. |
| Topo do app numa cor fixa nos dois temas | [frontend#290](https://github.com/nunesvictor/ishinydex-frontend/issues/290) | **Testado e desfeito na v2.13.0** (betas 1 a 4): o PWA do iPhone não deixa o app controlar a barra de status, que segue o tema da hora em que o app abre. Só reabrir se o iOS passar a respeitar a `theme-color` ou o `black-translucent`. |
| Tema Pokébola (paleta A) | [frontend#244](https://github.com/nunesvictor/ishinydex-frontend/issues/244) | **Sem previsão** (usuário, 2026-10-25: desmotivado depois do teste do topo grafite, #290). **Depois de #162** (identidade C como padrão na v2.12.0, com a paleta como dado). Vermelho como cor principal e amarelo nos destaques. A escolha da paleta entra na tela Ajustes → Aparência, que chega na v2.17.0 com o modo claro, escuro ou automático ([frontend#273](https://github.com/nunesvictor/ishinydex-frontend/issues/273)); o theme-color acompanha no boot. Mock pronto no canvas. |
| Tema Logo (paleta B) | [frontend#245](https://github.com/nunesvictor/ishinydex-frontend/issues/245) | **Sem previsão**, como a #244. **Depois de #162.** Azul e amarelo da logo, barra superior amarela (pede cor própria da barra na paleta). Mesma escolha de tema da #244; quem sair primeiro leva a tela. Mock pronto no canvas. |

## Dados e catálogo
| Ideia | Issue | Notas |
| --- | --- | --- |
| PersonalDex com diferenças de gênero (Living Form) | [backend#120](https://github.com/nunesvictor/ishinydex-backend/issues/120) → [frontend#247](https://github.com/nunesvictor/ishinydex-frontend/issues/247) | **Depois da v2.13.0 (#34).** A quarta chave da planilha de referência: um slot por gênero nas espécies com diferença visual. O catálogo passa a exportar `has_gender_differences` (o backend entra primeiro), e o slot ganha gênero, com schema novo do arquivo. Mock antes. |
| Gerenciar arquivos de save (Virtual Console e backups do Checkpoint) | [frontend#225](https://github.com/nunesvictor/ishinydex-frontend/issues/225) | [Análise de viabilidade](ideias/arquivos-de-save.md): ≈ 2,5× a v2.9.0 em fases; decidir identidade do espécime e licença antes. Ler (só leitura, no aparelho) a party e as boxes dos arquivos de save, para conferir espécimes e preencher o "Encontrei!". Vale para jogos que não chegam ao HOME: saves e caçadas não dependem disso. |
| Histórico de transferências do espécime entre HOME e saves | [backend#65](https://github.com/nunesvictor/ishinydex-backend/issues/65) | Permitiria regras de "só ida" por espécime (ex.: FRLG). Inclui decidir a marca "Já visitou o Champions" depois da visita, como no HOME ([frontend#174](https://github.com/nunesvictor/ishinydex-frontend/issues/174)). |
| Golpes do Legends: Z-A e os de ovo do SV, por curadoria | [backend#137](https://github.com/nunesvictor/ishinydex-backend/issues/137) | A PokéAPI não tem os golpes do Z-A e não tem previsão para eles ([pokeapi#1332](https://github.com/PokeAPI/pokeapi/issues/1332)); também faltam golpes de ovo do SV e golpes por tutor de Hisui. Decidido em 2026-10-30: um script nosso gera a curadoria a partir da Bulbapedia, conferida antes de entrar. O app não muda. Sem prazo: oferecer os dados num PR à PokéAPI, só depois de verificados e testados minuciosamente. |
| Golpes do Move Reminder (modo `reminder`) e `api-data` atualizado | [backend#152](https://github.com/nunesvictor/ishinydex-backend/issues/152) | O `api-data` mais novo traz o modo `reminder`, que o `exportcatalog` recusa; por isso o workflow Catálogo ficou fixo no `447bd5c` (#150). Aceitar o modo no backend, dar um rótulo no app (aba Golpes) e atualizar o `API_DATA_SHA`. |
| Locais e métodos de encontro por forma e jogo, e o guia de caça da forma | [backend#153](https://github.com/nunesvictor/ishinydex-backend/issues/153) → [frontend#476](https://github.com/nunesvictor/ishinydex-frontend/issues/476) | [Estimativa](ideias/metodos-por-forma.md) de 2026-12-30: 4 fases; métodos no catálogo (+10 a 15%), os locais em arquivo à parte. Pedido em 2026-12-24. Avaliar antes a cobertura da PokéAPI (`encounters`) nos jogos novos e o peso no `catalog.json`; as faltas, por curadoria, como a #137. O backend entra primeiro. |

## Plataforma e documentação
| Ideia | Issue | Notas |
| --- | --- | --- |
| Releases com binários: Linux, Windows, Android e macOS | [#50](https://github.com/nunesvictor/ishinydex/issues/50) | Ligado à meta do app nativo. |
| Documentação técnica separada do README | [#49](https://github.com/nunesvictor/ishinydex/issues/49) | |
| Conferir os dados do app instalado depois de ~7 dias sem uso (iOS) | [#83](https://github.com/nunesvictor/ishinydex/issues/83) | Verificação manual, não é código. |
| App nativo: caçada aberta na tela bloqueada e na Dynamic Island | [frontend#496](https://github.com/nunesvictor/ishinydex-frontend/issues/496) | **4º.** Live Activity (`live_activities`), com atualização local. O teste da #485 passou (ishinydex#340); o widget entra na v2.35.0. |
| App nativo: notificações locais das caçadas | [frontend#497](https://github.com/nunesvictor/ishinydex-frontend/issues/497) | **5º.** Fim do intervalo do +1, marcos da cadeia, caçada parada. `flutter_local_notifications`, sem push de servidor. |
| App nativo: sync do Dropbox em segundo plano | [frontend#500](https://github.com/nunesvictor/ishinydex-frontend/issues/500) | **8º**, extra sem garantia: o iOS decide quando roda (`BGTaskScheduler`). |
| App nativo: buscar Pokémon pelo Spotlight | [frontend#501](https://github.com/nunesvictor/ishinydex-frontend/issues/501) | **9º.** Core Spotlight com as formas do catálogo, abrindo por link interno. |
