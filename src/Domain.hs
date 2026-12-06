module Domain
  ( procurarLivro, procurarUtilizador, livrosDisponiveis
  , pesquisarPorTitulo, pesquisarPorAutor, contarLivros
  , podeRequisitar, requisicoesDoUtilizador
  , pesquisarPor, requisicoesAtivas, requisitar, devolver
  , Sessao, autenticar, perfilSessao, verificarAdmin
  , adicionarLivro, editarLivro, removerLivro, registarUtilizador
  , listarUtilizadores, editarUtilizador, removerUtilizador
  , listarRequisicoes, minhasRequisicoes, estatisticas
  ) where

import Data.Char (toLower, isSpace)
import Data.List (isInfixOf, foldl', find)
import Model

-- Pesquisa recursiva com pattern matching.
procurarLivro :: IdLivro -> Biblioteca -> Maybe Livro
procurarLivro _ [] = Nothing
procurarLivro identificador (livro:restantes)
  | idLivro livro == identificador = Just livro
  | otherwise = procurarLivro identificador restantes

procurarUtilizador :: IdUtilizador -> Utilizadores -> Maybe Utilizador
procurarUtilizador _ [] = Nothing
procurarUtilizador identificador (utilizador:restantes)
  | idUtilizador utilizador == identificador = Just utilizador
  | otherwise = procurarUtilizador identificador restantes

-- Recursao explicita para contar livros.
contarLivros :: Biblioteca -> Int
contarLivros [] = 0
contarLivros (_:restantes) = 1 + contarLivros restantes

livrosDisponiveis :: Biblioteca -> Biblioteca
livrosDisponiveis = filter disponivel

normalizar :: String -> String
normalizar = map toLower

pesquisarPorTitulo :: String -> Biblioteca -> Biblioteca
pesquisarPorTitulo = pesquisarPor titulo

pesquisarPorAutor :: String -> Biblioteca -> Biblioteca
pesquisarPorAutor = pesquisarPor autor

-- Confirma que o utilizador existe e o livro esta disponivel.
-- Consulta simples; a operacao requisitar devolve um novo estado.
podeRequisitar :: IdUtilizador -> IdLivro -> Utilizadores -> Biblioteca -> Bool
podeRequisitar uid lid utilizadores biblioteca =
  case (procurarUtilizador uid utilizadores, procurarLivro lid biblioteca) of
    (Just u, Just livro) -> perfil u == Leitor && disponivel livro
    _ -> False

requisicoesDoUtilizador :: IdUtilizador -> Requisicoes -> Requisicoes
requisicoesDoUtilizador uid = filter (\r -> utilizadorId r == uid)

-- HOF: recebe uma funcao que seleciona o campo a pesquisar.
pesquisarPor :: (Livro -> String) -> String -> Biblioteca -> Biblioteca
pesquisarPor campo termo = filter (isInfixOf (normalizar termo) . normalizar . campo)

requisicoesAtivas :: Requisicoes -> Requisicoes
requisicoesAtivas = filter ativa

-- Converte uma pesquisa opcional num resultado com erro explicito.
exigir :: Erro -> Maybe a -> Either Erro a
exigir erro = maybe (Left erro) Right

alterarDisponibilidade :: IdLivro -> Bool -> Biblioteca -> Biblioteca
alterarDisponibilidade lid valor = map atualizar
  where atualizar l | idLivro l == lid = l { disponivel = valor }
                    | otherwise = l

-- O construtor de Sessao nao e exportado: so autenticar cria sessoes.
data Sessao = Sessao IdUtilizador String String Perfil deriving (Eq)

perfilSessao :: Sessao -> Perfil
perfilSessao (Sessao _ _ _ p) = p

autenticar :: String -> String -> Estado -> Either Erro Sessao
autenticar login senha estado =
  case find corresponde (utilizadores estado) of
    Just u -> Right (Sessao (idUtilizador u) login senha (perfil u))
    Nothing -> Left CredenciaisInvalidas
  where
    corresponde u = username u == login && password u == senha &&
      (if perfil u == Administrador
       then login == adminUsername && senha == adminPassword
       else normalizar login /= adminUsername)

validarSessao :: Sessao -> Estado -> Either Erro Utilizador
validarSessao sessao@(Sessao uid login senha _) estado = do
  atual <- autenticar login senha estado
  if atual == sessao
    then exigir UtilizadorInexistente (procurarUtilizador uid (utilizadores estado))
    else Left CredenciaisInvalidas

verificarAdmin :: Sessao -> Estado -> Either Erro ()
verificarAdmin sessao estado = do
  u <- validarSessao sessao estado
  if perfil u == Administrador then Right () else Left SemPermissao

verificarLeitor :: Sessao -> Estado -> Either Erro IdUtilizador
verificarLeitor sessao estado = do
  u <- validarSessao sessao estado
  if perfil u == Leitor then Right (idUtilizador u) else Left SemPermissao

registarUtilizador :: IdUtilizador -> String -> String -> String -> Estado -> Either Erro Estado
registarUtilizador uid n login senha estado
  | uid <= 0 || all isSpace n || null login || any isSpace login || all isSpace senha = Left DadosInvalidos
  | procurarUtilizador uid (utilizadores estado) /= Nothing || any ((== uid) . utilizadorId) (requisicoes estado) = Left UtilizadorDuplicado
  | normalizar login == adminUsername || any ((== normalizar login) . normalizar . username) (utilizadores estado) = Left UsernameDuplicado
  | otherwise = Right (estado { utilizadores = utilizadores estado ++ [Utilizador uid n login senha Leitor] })

requisitar :: Sessao -> IdLivro -> Estado -> Either Erro Estado
requisitar sessao lid estado = do
  uid <- verificarLeitor sessao estado
  livro <- exigir LivroInexistente (procurarLivro lid (catalogo estado))
  if not (disponivel livro) || any ((== lid) . livroId) (requisicoesAtivas (requisicoes estado))
    then Left LivroIndisponivel
    else Right (estado { catalogo = alterarDisponibilidade lid False (catalogo estado)
                       , requisicoes = requisicoes estado ++ [Requisicao novoId lid uid True] })
  where novoId = 1 + foldl' max 0 (map idRequisicao (requisicoes estado))

devolver :: Sessao -> IdLivro -> Estado -> Either Erro Estado
devolver sessao lid estado = do
  uid <- verificarLeitor sessao estado
  _ <- exigir LivroInexistente (procurarLivro lid (catalogo estado))
  let corresponde r = ativa r && livroId r == lid && utilizadorId r == uid
      fechar r | corresponde r = r { ativa = False }
               | otherwise = r
  if any corresponde (requisicoes estado)
    then Right (estado { catalogo = alterarDisponibilidade lid True (catalogo estado)
                       , requisicoes = map fechar (requisicoes estado) })
    else Left SemRequisicaoAtiva

-- Gestao administrativa
livroValido :: Livro -> Bool
livroValido l = idLivro l > 0 && not (all isSpace (titulo l)) && not (all isSpace (autor l)) && anoPublicacao l > 0

adicionarLivro :: Sessao -> Livro -> Estado -> Either Erro Estado
adicionarLivro sessao livro estado = do
  verificarAdmin sessao estado
  if not (livroValido livro) || not (disponivel livro) then Left DadosInvalidos
  else if procurarLivro (idLivro livro) (catalogo estado) /= Nothing || any ((== idLivro livro) . livroId) (requisicoes estado) then Left LivroDuplicado
  else Right (estado { catalogo = catalogo estado ++ [livro] })

editarLivro :: Sessao -> IdLivro -> String -> String -> Int -> Estado -> Either Erro Estado
editarLivro sessao lid t a ano estado = do
  verificarAdmin sessao estado
  livro <- exigir LivroInexistente (procurarLivro lid (catalogo estado))
  let novo = livro { titulo = t, autor = a, anoPublicacao = ano }
  if not (livroValido novo) then Left DadosInvalidos
  else Right (estado { catalogo = map (\l -> if idLivro l == lid then novo else l) (catalogo estado) })

removerLivro :: Sessao -> IdLivro -> Estado -> Either Erro Estado
removerLivro sessao lid estado = do
  verificarAdmin sessao estado
  _ <- exigir LivroInexistente (procurarLivro lid (catalogo estado))
  if any ((== lid) . livroId) (requisicoesAtivas (requisicoes estado)) then Left LivroComRequisicaoAtiva
  else Right (estado { catalogo = filter ((/= lid) . idLivro) (catalogo estado) })

-- A listagem nao apresenta palavras-passe.
listarUtilizadores :: Sessao -> Estado -> Either Erro [(IdUtilizador, String, String)]
listarUtilizadores sessao estado = do
  verificarAdmin sessao estado
  Right (map (\u -> (idUtilizador u, nome u, username u)) (filter ((== Leitor) . perfil) (utilizadores estado)))

editarUtilizador :: Sessao -> IdUtilizador -> String -> Estado -> Either Erro Estado
editarUtilizador sessao uid n estado = do
  verificarAdmin sessao estado
  u <- exigir UtilizadorInexistente (procurarUtilizador uid (utilizadores estado))
  if perfil u == Administrador then Left ContaAdministradorProtegida
  else if all isSpace n then Left DadosInvalidos
  else Right (estado { utilizadores = map (\x -> if idUtilizador x == uid then x { nome = n } else x) (utilizadores estado) })

removerUtilizador :: Sessao -> IdUtilizador -> Estado -> Either Erro Estado
removerUtilizador sessao uid estado = do
  verificarAdmin sessao estado
  u <- exigir UtilizadorInexistente (procurarUtilizador uid (utilizadores estado))
  if perfil u == Administrador then Left ContaAdministradorProtegida
  else if any ((== uid) . utilizadorId) (requisicoesAtivas (requisicoes estado)) then Left UtilizadorComRequisicoesAtivas
  else Right (estado { utilizadores = filter ((/= uid) . idUtilizador) (utilizadores estado) })

listarRequisicoes :: Sessao -> Estado -> Either Erro Requisicoes
listarRequisicoes sessao estado = do
  verificarAdmin sessao estado
  Right (requisicoes estado)

minhasRequisicoes :: Sessao -> Estado -> Either Erro Requisicoes
minhasRequisicoes sessao estado = do
  uid <- verificarLeitor sessao estado
  Right (requisicoesDoUtilizador uid (requisicoes estado))

estatisticas :: Sessao -> Estado -> Either Erro Estatisticas
estatisticas sessao estado = do
  verificarAdmin sessao estado
  let (total, livres) = foldl' contar (0, 0) (catalogo estado)
      contar (t, d) l = (t + 1, d + if disponivel l then 1 else 0)
      ativas = length (requisicoesAtivas (requisicoes estado))
      pessoas = length (filter ((== Leitor) . perfil) (utilizadores estado))
  Right (Estatisticas total livres ativas pessoas)
