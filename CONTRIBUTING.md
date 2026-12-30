# Fluxo de trabalho

O código da aplicação vive em
[ishinydex-backend](https://github.com/nunesvictor/ishinydex-backend) e
[ishinydex-frontend](https://github.com/nunesvictor/ishinydex-frontend), cada
um com o seu fluxo (ver o `CONTRIBUTING.md` de cada). Este repositório só
**junta os dois**: submodules, a publicação no GitHub Pages, as releases e a
documentação para quem usa o app.

1. **Issue** descrevendo a mudança (em pt-BR).
2. **Branch** `<número>-<resumo>`, a partir da `main` atualizada.
3. **Pull request** com `Closes #<número>`. O CI confere se os submodules
   apontam para commits da `main` de cada repositório e a sintaxe dos
   scripts.
4. **Revisão e squash merge** pelo dono do repositório. A branch é apagada
   sozinha.

## GitGuardian

O [GitGuardian](https://www.gitguardian.com/) é um app do GitHub que procura
segredos em cada push dos três repositórios, e o check dele
("GitGuardian Security Checks") é obrigatório na `main`. Se o serviço ficar
lento, o dono pode suspender a obrigatoriedade por um tempo:

```sh
tool/gitguardian.py status
tool/gitguardian.py suspend --motivo "o que aconteceu"
tool/gitguardian.py resume   # volta ao padrão
```

O app continua rodando e reportando; só deixa de bloquear o merge. A
suspensão fica registrada na variável `GITGUARDIAN` de cada repositório
(`ativo` é o padrão), e a CI dos três avisa em cada execução enquanto ela
durar.

## Versões e releases

- **SemVer** com `v`: `vMAJOR.MINOR.PATCH`. MINOR para funcionalidades,
  PATCH para correções, MAJOR quando algo deixa de ser compatível.
  Pré-releases: `v2.0.0-alpha.1`, `v2.0.0-beta.1`, `v2.0.0-rc.1`.
- **Uma versão para o produto:** a mesma tag anotada nos três repositórios,
  nos commits que os submodules apontam na `main` daqui. A release do GitHub
  (com as notas) fica só neste repositório.
- **A versão vem da tag**, não de arquivo: o build do frontend recebe
  `APP_VERSION` (no Pages, `git describe --tags`) e a mostra em Ajustes. A versão do `pubspec.yaml` e do `pyproject.toml` não é
  usada.
- **Versões de dados** (a partir da arquitetura local-first, #48) são
  separadas da versão do app: o arquivo de sync tem um `schemaVersion`
  inteiro e o pacote do catálogo usa a data (`catalog-AAAA.MM.DD`).

Linha do tempo: `v1.0.0` é a última versão com servidor; as etapas da
migração local-first saem como `v2.0.0-alpha.N`/`-beta.N`, e a `v2.0.0` é a
migração concluída.

### Como fazer uma release

Com o bump dos submodules já na `main`:

```sh
git checkout main && git pull --ff-only && git submodule update --init
tool/release.py v1.1.0 --dry-run   # confere e mostra as notas
tool/release.py v1.1.0             # tags nos três repositórios + release
```

Sem a máquina, a mesma coisa pelo GitHub: **Actions → Release → Run
workflow**, com a `tag` e `dry_run` marcado (as notas saem no log); depois
de novo, sem o `dry_run`. O workflow roda o mesmo `tool/release.py` com o
secret `RELEASE_TOKEN`: um *fine-grained personal access token* com acesso
só aos três repositórios e a permissão **Contents: read and write** (o
token do Actions de um repositório não cria tags nos outros). Quando ele
vencer, o workflow avisa que falta o token; a release pela máquina continua
funcionando.

O script recusa a release se este repositório não estiver na `origin/main`,
se um submodule apontar para um commit fora da `main` dele ou se a tag já
existir. As notas juntam os PRs dos três repositórios desde a release
anterior (a última versão final, para uma versão final), agrupados pelo
prefixo do título: `feat` → Novidades, `fix` → Correções, `perf`, `docs`;
o resto vai para Manutenção. Por isso o título do PR segue o padrão
`tipo: descrição`. No CI, ele só roda com o `RELEASE_TOKEN`, porque o token
do CI de um repositório não cria tags nos outros.

### GitHub Pages

A tag `v*` publica o app em `https://<dono>.github.io/<repositório>/`
(workflow **Pages**): na raiz, o **modo local** (os dados ficam no aparelho);
em `/demo/`, a demonstração com dados de exemplo. O site é
montado por `tool/build_pages.sh <versão> <base-href> <saída>`, que também
roda na máquina (com o Flutter no PATH): app na raiz, páginas fixas de
`site/` junto, e o app carregado de `v/<hash>/` (cache-busting). O script
falha se algum endereço `github.io` aparecer no código: uma cópia nunca pode
depender do Pages de outra pessoa. O catálogo vai junto, em
`catalog/catalog.json`: a versão fixada em `catalog.version` é baixada da
release do backend (só no build) e a demonstração passa a usá-lo
(`CATALOG_URL`). Para trocar de catálogo, rode o workflow **Catálogo** no
backend e atualize o `catalog.version` num PR. O ambiente `github-pages` aceita publicar
a partir da `main` e das tags `v*`.

### App nativo do iPhone (.ipa)

A mesma tag `v*` também dispara o workflow **iOS (.ipa)**. Ele gera o app
nativo sem assinatura (`ishinydex-<tag>-ios.ipa`) e o anexa à release, para
instalar por sideload (iloader ou SideStore). Fica separado do Pages: o PWA
vem primeiro, e uma falha no iPhone não segura o site. O app baixa o catálogo
do próprio Pages e usa a mesma `DROPBOX_APP_KEY`. No nativo, o login do
Dropbox abre na janela de login do iOS e volta ao app pela página de ponte
`site/dropbox/` (frontend#421), que repassa o código ao esquema
`ishinydex://dropbox`. O endereço dela (`<Pages>/dropbox/`) tem de estar em
**Redirect URIs** no painel do app do Dropbox. Colar o código que o Dropbox
mostra (frontend#420) fica de reserva. Para gerar de
novo o `.ipa` de uma tag já publicada: **Actions → iOS (.ipa) → Run
workflow**, com a tag.

Depois de anexar o `.ipa`, o mesmo workflow atualiza a **fonte do BariStore**
(#335): o `altsource.json`, no formato do AltStore, que o `tool/altsource.py`
monta com as versões (a mais nova primeiro) e o link de cada `.ipa`. Ela fica
no branch `altsource`, fora da `main`, num endereço fixo:

```
https://raw.githubusercontent.com/nunesvictor/ishinydex/altsource/altsource.json
```

No BariStore: **Opções › Sources**, adicionar esse endereço e instalar o
iShinyDex pela fonte. A partir daí, cada release aparece nas atualizações do
BariStore. Um app instalado por link direto não tem fonte e não é atualizado.

Para passar um app já instalado por link para a fonte, instale pela fonte
**por cima**, sem remover o app (remover apaga os dados dele). Depois, o
iPhone pede para permitir de novo o app do desenvolvedor: **Ajustes › Geral ›
VPN e Gerenciamento de Dispositivos** (#337; confirmado no aparelho com o
BrewDex).

Se as ações do app (o "+1 na caçada" e as outras, frontend#494) não
aparecerem no **app Atalhos** depois de instalar ou atualizar, **reinicie o
iPhone**: só então o iOS as cadastrou (#342; confirmado no aparelho com a
v2.34.0). As frases do próprio app na Siri ("Mais um no iShinyDex") não
funcionam com o app instalado pelo BariStore, que troca o identificador dele
(frontend#503). Para usar pela Siri, crie no app Atalhos um atalho com a ação
e um nome próprio (por exemplo, "Mais um na caçada"), e diga esse nome.

## Atualizar os submodules

O Dependabot abre os PRs toda semana. Para fazer à mão:

```sh
git submodule update --remote backend frontend
git commit -am "chore(deps): atualizar submodules"
```

Quando um PR daqui depende de mudanças nos outros repositórios, mergeie
primeiro os PRs de lá e só então atualize o submodule aqui.
