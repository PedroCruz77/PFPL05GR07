module Main where

import Model
import Domain
import SampleData
import System.IO (hFlush, stdout)
import Text.Read (readMaybe)

ler :: String -> IO String
ler mensagem = putStr mensagem >> hFlush stdout >> getLine

lerInt :: String -> IO Int
lerInt mensagem = do
  valor <- ler mensagem
  case readMaybe valor of
    Just n -> return n
    Nothing -> putStrLn "Introduza um numero valido." >> lerInt mensagem

mostrarLivro :: Livro -> IO ()
mostrarLivro l = putStrLn (show (idLivro l) ++ " | " ++ titulo l ++ " | " ++ autor l ++ " | " ++ show (anoPublicacao l) ++ " | " ++ if disponivel l then "Disponivel" else "Indisponivel")

listarLivros :: Biblioteca -> IO ()
listarLivros [] = putStrLn "Sem livros."
listarLivros livros = mapM_ mostrarLivro livros

mostrarResultado :: Show a => Either Erro a -> IO ()
mostrarResultado (Left erro) = putStrLn ("Erro: " ++ show erro)
mostrarResultado (Right valor) = print valor

aplicar :: Estado -> Either Erro Estado -> IO Estado
aplicar estado (Left erro) = putStrLn ("Erro: " ++ show erro) >> return estado
aplicar _ (Right novo) = putStrLn "Operacao realizada com sucesso." >> return novo

main :: IO ()
main = menuInicial estadoExemplo

menuInicial :: Estado -> IO ()
menuInicial estado = do
  putStrLn "\n=== SISTEMA DE BIBLIOTECA ==="
  putStrLn "1. Registar\n2. Login\n0. Sair"
  opcao <- ler "Escolha uma opcao: "
  case opcao of
    "1" -> do
      n <- ler "Nome: "
      login <- ler "Username: "
      senha <- ler "Password: "
      let uid = 1 + maximum (0 : map idUtilizador (utilizadores estado) ++ map utilizadorId (requisicoes estado))
      novo <- aplicar estado (registarUtilizador uid n login senha estado)
      menuInicial novo
    "2" -> do
      login <- ler "Username: "
      senha <- ler "Password: "
      case autenticar login senha estado of
        Left erro -> print erro >> menuInicial estado
        Right sessao -> do
          putStrLn "Login realizado com sucesso."
          case perfilSessao sessao of
            Administrador -> menuAdmin sessao estado
            Leitor -> menuLeitor sessao estado
    "0" -> putStrLn "Ate breve!"
    _ -> putStrLn "Opcao invalida." >> menuInicial estado

menuAdmin :: Sessao -> Estado -> IO ()
menuAdmin sessao estado = do
  putStrLn "\n=== ADMINISTRADOR ==="
  putStrLn "1. Listar livros\n2. Adicionar livro\n3. Editar livro\n4. Remover livro\n5. Ver utilizadores\n6. Editar utilizador\n7. Remover utilizador\n8. Ver requisicoes\n9. Estatisticas\n0. Sair\nL. Terminar sessao (Logout)"
  opcao <- ler "Escolha uma opcao: "
  let continuar = menuAdmin sessao
      alterar resultado = aplicar estado resultado >>= continuar
  case opcao of
    "1" -> listarLivros (catalogo estado) >> continuar estado
    "2" -> do
      lid <- lerInt "ID do livro: "
      t <- ler "Titulo: "
      a <- ler "Autor: "
      ano <- lerInt "Ano: "
      alterar (adicionarLivro sessao (Livro lid t a ano True) estado)
    "3" -> do
      lid <- lerInt "ID do livro: "
      t <- ler "Novo titulo: "
      a <- ler "Novo autor: "
      ano <- lerInt "Novo ano: "
      alterar (editarLivro sessao lid t a ano estado)
    "4" -> do
      lid <- lerInt "ID do livro: "
      alterar (removerLivro sessao lid estado)
    "5" -> mostrarResultado (listarUtilizadores sessao estado) >> continuar estado
    "6" -> do
      uid <- lerInt "ID do utilizador: "
      n <- ler "Novo nome: "
      alterar (editarUtilizador sessao uid n estado)
    "7" -> do
      uid <- lerInt "ID do utilizador: "
      alterar (removerUtilizador sessao uid estado)
    "8" -> mostrarResultado (listarRequisicoes sessao estado) >> continuar estado
    "9" -> mostrarResultado (estatisticas sessao estado) >> continuar estado
    "0" -> putStrLn "Ate breve!"
    "L" -> menuInicial estado
    "l" -> menuInicial estado
    _ -> putStrLn "Opcao invalida." >> continuar estado

menuLeitor :: Sessao -> Estado -> IO ()
menuLeitor sessao estado = do
  putStrLn "\n=== LEITOR ==="
  putStrLn "1. Listar livros\n2. Pesquisar titulo\n3. Pesquisar autor\n4. Livros disponiveis\n5. Requisitar livro\n6. Devolver livro\n7. Minhas requisicoes\n0. Sair\nL. Terminar sessao (Logout)"
  opcao <- ler "Escolha uma opcao: "
  let continuar = menuLeitor sessao
      alterar resultado = aplicar estado resultado >>= continuar
  case opcao of
    "1" -> listarLivros (catalogo estado) >> continuar estado
    "2" -> do
      termo <- ler "Titulo: "
      listarLivros (pesquisarPorTitulo termo (catalogo estado))
      continuar estado
    "3" -> do
      termo <- ler "Autor: "
      listarLivros (pesquisarPorAutor termo (catalogo estado))
      continuar estado
    "4" -> listarLivros (livrosDisponiveis (catalogo estado)) >> continuar estado
    "5" -> do
      lid <- lerInt "ID do livro: "
      alterar (requisitar sessao lid estado)
    "6" -> do
      lid <- lerInt "ID do livro: "
      alterar (devolver sessao lid estado)
    "7" -> mostrarResultado (minhasRequisicoes sessao estado) >> continuar estado
    "0" -> putStrLn "Ate breve!"
    "L" -> menuInicial estado
    "l" -> menuInicial estado
    _ -> putStrLn "Opcao invalida." >> continuar estado
