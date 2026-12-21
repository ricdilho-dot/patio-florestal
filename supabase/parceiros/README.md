# Pátio Florestal — versão de avaliação para parceiros

Esta branch é a área de desenvolvimento da versão multi-pátio. A branch `main` permanece como aplicativo oficial e não deve receber estas alterações durante a fase de testes.

## Objetivo da avaliação

- Cada parceiro cria uma conta própria.
- Cada conta cria seu próprio pátio.
- Cada pátio tem estoque, numeração, lotes, saídas, cadastros, histórico e sincronização independentes.
- Nenhum usuário de um pátio pode ler ou alterar os dados de outro.
- Todas as funções operacionais ficam liberadas durante a avaliação; não há cobrança nesta fase.

## Decisão de segurança

A versão de parceiros deve usar um projeto Supabase separado do projeto oficial. Isso mantém os dados operacionais atuais isolados e permite configurar autenticação, tabelas e políticas de segurança sem tocar no banco de produção.

O arquivo `supabase/parceiros/001_base_multiplos_patio.sql` cria tabelas e funções novas com prefixo `partner_`. Ele não altera as tabelas ou funções usadas pelo aplicativo oficial.

## Próximas etapas

1. Criar um projeto Supabase exclusivo para parceiros.
2. Executar o SQL acima nesse projeto novo e conferir as políticas de RLS.
3. Concluído: fluxo inicial de cadastro/login e criação do próprio pátio.
4. Concluído na primeira adaptação: leitura e gravação usam `partner_patio_state` e enviam o `patio_id`.
5. Concluído: o armazenamento local também usa uma chave exclusiva por pátio.
6. Pendente: testar com dois usuários e dois pátios diferentes, inclusive tentativas de acesso cruzado.
7. Pendente: publicar em um endereço separado e só então compartilhar o link com os parceiros.

## Estado atual

- Branch de desenvolvimento criada: `parceiros-teste`.
- Estrutura inicial de banco multi-pátio documentada e preparada em SQL.
- Projeto Supabase separado criado: `swqiwfdidotqffzvdzqq` (região São Paulo, status ativo).
- Estrutura de banco aplicada e conferida no projeto separado; RLS ativado nas três tabelas.
- O cadastro/login, criação de pátio e sincronização inicial foram adaptados na branch `parceiros-teste`.
- Cache do PWA e identificação visual separados da edição oficial.
- Ainda não existe link público de avaliação; falta publicar e realizar testes reais de isolamento com duas contas.
- A branch `main` e o banco Supabase oficial não foram alterados.
