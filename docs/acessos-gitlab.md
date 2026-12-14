# Gestão de acessos GitLab

## Restrição conhecida

O plano GitLab da equipe limita a **5 usuários ativos com acesso de escrita** simultaneamente (a confirmar nas configurações reais do grupo antes de qualquer alteração — GitLab conta "usuários ativos" de formas que variam por plano/namespace, então validar no próprio painel do grupo antes de agir com base só neste documento).

## Processo rotativo

1. Integrante conclui sua etapa de trabalho.
2. Confirma que todos os commits estão publicados (nenhum trabalho local pendente).
3. Confirma que não há branch temporária local não enviada.
4. Histórico e autoria dos commits são preservados — nunca reescrever histórico para "liberar" vaga.
5. Dupla DevOps (Walquiria ou Édina) ajusta o papel do integrante para leitura (Guest/Reporter), **se isso efetivamente liberar uma vaga** conforme as regras reais do plano.
6. Vaga liberada é atribuída ao próximo integrante que precisa de acesso de escrita.

## Regras fixas

- Walquiria e Édina sempre mantêm acesso adequado às atividades de DevOps — nunca são rebaixadas para liberar vaga.
- Nenhuma remoção ou alteração de permissão de qualquer integrante sem autorização explícita da pessoa responsável pela decisão (coordenação do grupo).
- Antes de qualquer alteração de acesso, validar no painel do GitLab do grupo como o plano atual contabiliza usuários ativos — este processo descrito aqui assume uma regra que pode não corresponder exatamente ao comportamento real do GitLab.

## Pendências a validar ainda

- [ ] Confirmar, no grupo GitLab real da equipe, se o plano é Free e como ele conta usuários ativos (por grupo, por namespace, por instância).
- [ ] Confirmar quem tem papel de Maintainer/Owner do grupo hoje.
