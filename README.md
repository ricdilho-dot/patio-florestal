# Pátio Florestal — Parceiros (ambiente de avaliação)

Esta branch contém uma edição separada do aplicativo, destinada a testes com pátios independentes. **Não publicar nem mesclar esta branch sobre `main`**: o aplicativo oficial continua na branch `main`.

## Arquitetura
- Front-end: `index.html`, usando Supabase JS v2 e chave publicável (sem chave secreta no navegador).
- Banco isolado: projeto Supabase `Pátio Florestal - Parceiros` (`swqiwfdidotqffzvdzqq`).
- Tabelas: `partner_patios`, `partner_memberships` e `partner_patio_state`, todas com RLS.
- Cada conta cria seu próprio pátio. A associação do usuário é verificada no banco; as funções RPC de criação e gravação validam a sessão e a associação.
- O estado operacional completo (lotes, toras, saídas, catálogos e histórico) é gravado por pátio, com controle otimista de versão para concorrência.
- O armazenamento local também usa uma chave exclusiva por UUID do pátio.
- Não há cobrança nem integração de pagamentos nesta fase.

## Estado de desenvolvimento
- [x] Branch independente criada.
- [x] Projeto Supabase separado e tabelas com RLS.
- [x] Cadastro/login e criação de pátio.
- [x] Leitura/gravação do estado do pátio.
- [x] Correção da leitura periódica para consultar somente `partner_patio_state`.
- [x] Sincronização automática após alterações locais.
- [ ] Testar cadastro, confirmação de e-mail e login com contas distintas.
- [ ] Testar isolamento entre dois pátios e concorrência entre aparelhos.
- [ ] Validar instalação PWA em hospedagem estática própria.

**Não considerar pronto para uso comercial antes de concluir os testes com duas ou três contas.**

## Link de avaliação inicial

Aplicativo de parceiros publicado em uma Edge Function do projeto Supabase separado:

https://swqiwfdidotqffzvdzqq.supabase.co/functions/v1/parceiros-app

Esta hospedagem inicial serve para testar o fluxo no navegador. A instalação PWA/atalho independente será tratada em uma etapa própria. Não usar dados reais de operação antes dos testes de isolamento e sincronização.
