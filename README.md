# Sistema de Gestão de Biblioteca

Programação Funcional — Turma PL5 — Grupo 7

- Pedro Cruz — al2024146634
- Hugo Mota — al2024144210

## Fase 1 — Modelação e núcleo funcional

Modelação de livros, utilizadores e requisições, pesquisas por identificador, título e autor, contagem de livros, disponibilidade e consulta de requisições.

## Fase 2 — Lógica funcional e interface interativa

O menu inicial permite registar uma conta, iniciar sessão ou sair. O mesmo login é utilizado por administradores e leitores; o perfil determina o menu apresentado.

### Administrador

- Listar, adicionar, editar e remover livros.
- Listar leitores registados, editar o seu nome e remover contas.
- Consultar todas as requisições e as estatísticas.
- Não regista contas de leitores.

### Leitor

- Registar autonomamente uma conta com nome, username e palavra-passe.
- Consultar o catálogo, pesquisar por título ou autor e listar livros disponíveis.
- Requisitar e devolver livros e consultar o próprio histórico.

### Regras de negócio

- O username `admin` está reservado; novas contas têm sempre o perfil Leitor.
- As operações administrativas exigem uma sessão de administrador válida.
- A conta do administrador está protegida contra edição e remoção.
- Livros e leitores com requisições ativas não podem ser removidos.
- Apenas o leitor responsável pode devolver um livro requisitado.
- Identificadores presentes no histórico não são reutilizados.
- As listagens de leitores não mostram palavras-passe.

## Executar

Na pasta principal do projeto, com GHC instalado:

```powershell
runghc -isrc app/Main.hs
```

Contas fictícias de exemplo:

| Perfil | Username | Palavra-passe |
| --- | --- | --- |
| Administrador | admin | Admin123 |
| Leitor | ana | Ana123 |
| Leitor | pedro | Pedro123 |

A opção `0` fecha a aplicação em qualquer menu principal. Nos menus autenticados, `L` termina a sessão e regressa ao menu inicial, mantendo o estado em memória.

## Testes

```powershell
runghc -isrc test/Tests.hs
```

O ficheiro contém 48 verificações, incluindo as 11 da Fase 1. Abrange casos normais, limites e erros de autenticação, registo, permissões, gestão, requisições e estatísticas. A execução da versão final deve ser confirmada localmente.

## Conceitos de programação funcional

Tipos algébricos, records, funções puras, recursão, pattern matching, guards, funções de ordem superior, `map`, `filter`, `foldl'`, composição, `Maybe` e `Either`. A lógica do domínio está separada das operações de IO.

## Estrutura

- `src/Model.hs` — tipos de dados e credenciais de exemplo.
- `src/Domain.hs` — regras de negócio, autenticação e sessões.
- `src/SampleData.hs` — estado inicial.
- `app/Main.hs` — menus interativos e IO.
- `test/Tests.hs` — testes.
- `relatorioPF.pdf` — relatório do projeto.

## Limitações e Fase 3

Os dados permanecem em memória durante a execução, incluindo após logout, mas perdem-se ao fechar a aplicação. A persistência em ficheiros fica para a Fase 3. As credenciais são académicas, públicas e guardadas em texto simples; o terminal pode mostrar a palavra-passe introduzida. Não utilizar credenciais reais. A melhoria da segurança e da interface fica para desenvolvimento posterior.

Repositório: https://github.com/PedroCruz77/PFPL05GR07
