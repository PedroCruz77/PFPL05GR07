# Proposta — Sistema de Gestão de Biblioteca

**Unidade curricular:** Programação Funcional  
**Turma:** PL5 — **Grupo:** 7  
**Equipa:** Pedro Cruz (al2024146634) e Hugo Mota (al2024144210)  
**Atualização:** Fase 2

## Problema
Uma biblioteca precisa de organizar o catálogo, acompanhar a disponibilidade dos livros e gerir as requisições dos seus utilizadores. É também necessário distinguir as operações dos leitores das operações reservadas à administração.

## Objetivos
Desenvolver uma aplicação em Haskell que permita consultar e pesquisar livros, verificar a disponibilidade, registar e autenticar leitores, efetuar requisições e devoluções e gerir o catálogo e os utilizadores. Pretende-se aplicar os conceitos de programação funcional, mantendo a lógica de negócio separada da interação com o utilizador.

## Utilizadores
- **Administrador:** responsável pela gestão do catálogo, dos leitores, das requisições e das estatísticas.
- **Leitor:** pode criar a própria conta, consultar o catálogo, requisitar e devolver livros e consultar o seu histórico.

## Funcionalidades

### Fase 1 — Modelação e núcleo funcional
- Listagem e pesquisa de livros por título e autor.
- Verificação de disponibilidade e contagem de livros.
- Identificação de utilizadores e consulta de requisições.

### Fase 2 — Lógica funcional e interface interativa
- Registo autónomo de leitores e autenticação através de um menu comum aos dois perfis.
- Menus distintos para administrador e leitor, com opção de sair (`0`) e terminar sessão (`L`) nos menus autenticados.
- Administrador: listar, adicionar, editar e remover livros; listar leitores, editar os seus nomes e remover contas; consultar todas as requisições e estatísticas.
- Leitor: consultar e pesquisar livros, listar os disponíveis, requisitar e devolver livros e consultar o próprio histórico.
- Estatísticas: total de livros, livros disponíveis, requisições ativas e leitores registados.

### Regras de negócio
- O nome de utilizador `admin` está reservado; as novas contas são sempre de leitores.
- O administrador não regista contas de leitores e a sua conta está protegida contra edição e remoção.
- As operações administrativas exigem uma sessão de administrador válida.
- Só podem ser requisitados livros disponíveis e apenas o leitor responsável pode devolver o livro.
- Livros e leitores com requisições ativas não podem ser removidos.
- Os identificadores presentes no histórico não são reutilizados.
- As listagens de leitores não apresentam palavras-passe.

## Dados
Livros, utilizadores e requisições são associados por identificadores únicos. Os livros incluem título, autor, ano de publicação e disponibilidade. Os utilizadores incluem nome, username, palavra-passe e perfil. As requisições associam um leitor a um livro e indicam se estão ativas. O estado da aplicação reúne estas entidades e permite calcular estatísticas.

## Entrada e saída
Na Fase 1, a aplicação apresentava uma demonstração no terminal com dados predefinidos. Na Fase 2, passou a disponibilizar menus interativos, leitura de opções e dados introduzidos pelo utilizador, mensagens de sucesso e erro e apresentação de listagens e estatísticas. O estado é mantido em memória durante a execução, incluindo após terminar sessão.

## Componente funcional
São utilizados tipos algébricos, records, funções puras, recursão, pattern matching, guards, listas, funções de ordem superior, composição, `map`, `filter`, `foldl'`, `Maybe` e `Either`. As operações do domínio produzem resultados ou erros explícitos e a interação através de IO encontra-se separada no módulo principal.

## Complexidade
A complexidade resulta da associação entre entidades, validação de credenciais e permissões, verificação de disponibilidade, gestão de estados das requisições, manutenção da consistência dos dados, cálculo de estatísticas e tratamento de erros sem alterar o estado quando uma operação falha.

## Testes e validação
A Fase 2 inclui 48 verificações no ficheiro `test/Tests.hs`, abrangendo casos normais, limites e erros de autenticação, registo, permissões, gestão do catálogo, requisições, devoluções e estatísticas. Segundo a validação realizada pelo grupo, todos os testes passaram.

```powershell
runghc -isrc app/Main.hs
runghc -isrc test/Tests.hs
```

## Fase 3 — Desenvolvimento previsto
- Implementar persistência em ficheiros, permitindo recuperar os dados após fechar a aplicação.
- Melhorar a interface e a robustez da interação com o utilizador.
- Rever a segurança das credenciais, atualmente guardadas em texto simples para fins académicos.
- Validar as novas funcionalidades com testes adicionais e atualizar a documentação.

Estas funcionalidades são previstas para desenvolvimento posterior e não fazem parte da implementação concluída da Fase 2.
