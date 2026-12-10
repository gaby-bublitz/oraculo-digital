# Checklist de onboarding

Para cada integrante que recebe acesso de escrita ao grupo GitLab (lembrando o limite de 5 usuários ativos — ver [acessos-gitlab.md](acessos-gitlab.md)).

## Antes de começar

- [ ] Confirmar qual(is) repositório(s) vai usar (`backend-java`, `backend-csharp`, `frontend-flutter` ou `devops-infra`).
- [ ] Receber acesso de escrita no GitLab (DevOps concede, rotativo conforme necessidade).
- [ ] Clonar o repositório correspondente.
- [ ] Ler o `README.md` do repositório e a [estratégia de branches](estrategia-git.md) e [restrições da fase atual](restricoes-fase-atual.md) neste repositório `docs`.
- [ ] Confirmar instalação local das ferramentas da própria stack (JDK/Maven, .NET SDK, Flutter SDK, Docker).
- [ ] Confirmar acesso ao GitLab Runner (se aplicável) e às variáveis de pipeline necessárias.

## Fluxo de trabalho

- [ ] Nunca commitar direto em `hml` ou `main`.
- [ ] Criar branch temporária (`feature/*`, `fix/*`, `hotfix/*`, `docs/*`) a partir de `hml`.
- [ ] Abrir Merge Request para `hml` ao concluir.
- [ ] Aguardar pipeline (Validate → Test → Build → Security → Code Review → Merge Gate) antes de pedir merge.
- [ ] Resolver todas as discussões obrigatórias do MR.

## Ao concluir uma etapa (liberar vaga de usuário ativo)

- [ ] Confirmar que todos os commits foram publicados (sem trabalho local pendente).
- [ ] Confirmar que o MR foi mergeado ou está aguardando revisão (não abandonado).
- [ ] Avisar a dupla DevOps (Walquiria ou Édina) para ajuste de acesso (escrita → leitura, se isso de fato liberar vaga no plano).
- [ ] Indicar o próximo integrante que deve receber a vaga liberada.

## Dúvidas comuns

- "Posso instalar algo na minha máquina sem avisar?" — sim, na sua própria máquina de desenvolvimento. Instalação em infraestrutura compartilhada (runner, cluster) exige autorização da dupla DevOps.
- "Posso fazer push direto em `hml`?" — não, nunca. Sempre via Merge Request.
