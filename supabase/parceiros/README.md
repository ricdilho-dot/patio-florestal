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
3. Criar o fluxo de cadastro/login, criação do pátio e seleção do pátio.
4. Adaptar a cópia do aplicativo para ler e gravar em `partner_patio_state`, sempre enviando o `patio_id`.
5. Garantir que a chave de armazenamento local seja exclusiva por usuário/pátio, para não reaproveitar dados locais do aplicativo oficial.
6. Testar com dois usuários e dois pátios diferentes, inclusive tentando acessar dados cruzados.
7. Publicar a versão de avaliação em um endereço separado e só então compartilhar o link com os parceiros.

## Estado atual

- Branch de desenvolvimento criada: `parceiros-teste`.
- Estrutura inicial de banco multi-pátio documentada e preparada em SQL.
- Ainda não existe link público de avaliação nem cadastro de parceiros publicado.
- O SQL ainda não foi executado em um projeto Supabase; não inserir no projeto oficial.
- O aplicativo oficial na branch `main` não foi alterado.
