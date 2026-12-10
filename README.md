# frontend-flutter

Repositório do frontend Flutter do Grupo 02 (Hackathon SENAC).

## Aplicativo

Protótipo responsivo em Flutter Web para o Oráculo Digital. Inclui uma tela de acesso e as páginas Início, Perguntar, Fontes, Registrar, Equipe e Configurações.

A tela de acesso valida os campos e permite abrir o painel de demonstração. Ela não autentica usuários: acesso pelo Google, recuperação de senha e dados das páginas ainda precisam de serviços reais. Respostas, métricas e pessoas exibidas no painel são exemplos.

## Executar e testar

Na raiz deste repositório:

```shell
flutter pub get
flutter run -d chrome
flutter analyze
flutter test
flutter build web
```

## Equipe responsável

Manuela Frazão de Oliveira.

## Stack

Flutter Web. As dependências atuais requerem Flutter 3.44 ou superior (Dart 3.12); alinhe a versão usada na CI com a equipe DevOps antes de habilitar a pipeline. O deploy Web previsto usa Docker + Nginx no mesmo cluster EKS dos backends.

## Clonar o repositório

```bash
git clone git@gitlab.com:devs2blu-hackathon-grupo-02/frontend-flutter.git
```

## Branches e fluxo de Merge Request

`hml` (homologação) e `main` (produção) são as únicas branches permanentes, ambas protegidas — sem push direto, sem force push.

```bash
git checkout hml
git pull
git checkout -b feature/nome-da-mudanca
# ... commits ...
git push -u origin feature/nome-da-mudanca
```

Em seguida, abrir um Merge Request para `hml` na UI do GitLab. Depois de validado em homologação, um segundo MR promove `hml` para `main`. Detalhes completos (tipos de branch, Merge Gate, critérios de aprovação) em [estrategia-git.md](https://gitlab.com/devs2blu-hackathon-grupo-02/docs/-/blob/hml/estrategia-git.md), no repositório `docs`.

## Contrato da API

Telas, endpoints e exemplos de request e response para o backend: abra [docs/contrato-api.html](docs/contrato-api.html) no navegador.

## Documentação compartilhada

Arquitetura, onboarding, gestão de acessos e restrições da fase atual ficam no repositório [docs](https://gitlab.com/devs2blu-hackathon-grupo-02/docs).

## Pipeline de CI/CD

O `.gitlab-ci.yml` inclui os templates reutilizáveis de [devops-infra/gitlab-ci/templates/](https://gitlab.com/devs2blu-hackathon-grupo-02/devops-infra/-/tree/hml/gitlab-ci/templates) (`stages`, `security`, `merge-gate`, `deploy`, `flutter`). A pipeline continua **intencionalmente bloqueada** (`workflow: rules: when: never`) até a equipe DevOps confirmar a versão do Flutter, configurar as variáveis de CI e preparar o Merge Gate.

O alvo definido para este aplicativo é Web (`FLUTTER_TARGET=web`). Combine a reativação da pipeline com DevOps; não remova o bloqueio antes de concluir as configurações necessárias.

**Importante:** enquanto a pipeline está bloqueada, a exigência "Pipelines must succeed before merging can happen" está **desligada** nas configurações do projeto (Settings > Merge requests > Merge checks). Ao reativar a pipeline, marque novamente essa opção para restaurar o Merge Gate obrigatório.

## Status atual

Protótipo visual disponível para revisão. A autenticação, o conteúdo real e as integrações dependem da validação dos requisitos do desafio.
