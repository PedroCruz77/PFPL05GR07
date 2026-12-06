
module Main where

import Domain
import Model
import SampleData

verificar :: String -> Bool -> IO ()
verificar descricao resultado =
  if resultado then putStrLn ("OK: " ++ descricao)
  else error ("FALHOU: " ++ descricao)

main :: IO ()
main = do
  verificar "catalogo com 4 livros" (contarLivros livrosExemplo == 4)
  verificar "catalogo vazio" (contarLivros [] == 0)
  verificar "livro existente" (procurarLivro 1 livrosExemplo /= Nothing)
  verificar "livro inexistente" (procurarLivro 99 livrosExemplo == Nothing)
  verificar "3 livros disponiveis" (contarLivros (livrosDisponiveis livrosExemplo) == 3)
  verificar "pesquisa sem distinguir maiusculas" (length (pesquisarPorTitulo "MAIAS" livrosExemplo) == 1)
  verificar "pesquisa por autor" (length (pesquisarPorAutor "Saramago" livrosExemplo) == 2)
  verificar "requisicao permitida" (podeRequisitar 1 1 utilizadoresExemplo livrosExemplo)
  verificar "livro indisponivel" (not (podeRequisitar 1 2 utilizadoresExemplo livrosExemplo))
  verificar "utilizador inexistente" (not (podeRequisitar 99 1 utilizadoresExemplo livrosExemplo))
  verificar "historico de requisicoes" (length (requisicoesDoUtilizador 1 requisicoesExemplo) == 1)
  let e = estadoExemplo
      novo = Livro 5 "Mensagem" "Fernando Pessoa" 1934 True
      falha esperado resultado = case resultado of
        Left erro -> erro == esperado
        Right _ -> False
      sucesso resultado = case resultado of
        Right _ -> True
        Left _ -> False
  verificar "password admin errada" (falha CredenciaisInvalidas (autenticar "admin" "errada" e))
  verificar "username admin errado" (falha CredenciaisInvalidas (autenticar "outro" adminPassword e))
  verificar "login leitor errado" (falha CredenciaisInvalidas (autenticar "ana" "errada" e))
  verificar "username reservado" (falha UsernameDuplicado (registarUtilizador 4 "Teste" "ADMIN" "abc" e))
  verificar "username duplicado" (falha UsernameDuplicado (registarUtilizador 4 "Teste" "ana" "abc" e))
  verificar "id duplicado" (falha UtilizadorDuplicado (registarUtilizador 1 "Teste" "novo" "abc" e))
  verificar "nome vazio" (falha DadosInvalidos (registarUtilizador 4 " " "novo" "abc" e))
  verificar "registo e login leitor" (case registarUtilizador 4 "Maria" "maria" "abc" e of
    Right n -> case autenticar "maria" "abc" n of
      Right s -> perfilSessao s == Leitor
      Left _ -> False
    Left _ -> False)
  case (autenticar adminUsername adminPassword e, autenticar "ana" "Ana123" e, autenticar "pedro" "Pedro123" e) of
    (Right admin, Right ana, Right pedro) -> do
      verificar "perfil admin" (perfilSessao admin == Administrador)
      verificar "perfil leitor" (perfilSessao ana == Leitor)
      verificar "admin adiciona" (sucesso (adicionarLivro admin novo e))
      verificar "leitor nao adiciona" (falha SemPermissao (adicionarLivro ana novo e))
      verificar "livro duplicado" (falha LivroDuplicado (adicionarLivro admin (novo { idLivro = 1 }) e))
      verificar "livro invalido" (falha DadosInvalidos (adicionarLivro admin (novo { titulo = "" }) e))
      verificar "admin edita livro" (case editarLivro admin 1 "Novo" "Autor" 2020 e of
        Right n -> fmap titulo (procurarLivro 1 (catalogo n)) == Just "Novo"
        Left _ -> False)
      verificar "leitor nao edita livro" (falha SemPermissao (editarLivro ana 1 "Novo" "Autor" 2020 e))
      verificar "livro inexistente" (falha LivroInexistente (removerLivro admin 99 e))
      verificar "admin remove livro" (case removerLivro admin 1 e of
        Right n -> procurarLivro 1 (catalogo n) == Nothing
        Left _ -> False)
      verificar "livro requisitado protegido" (falha LivroComRequisicaoAtiva (removerLivro admin 2 e))
      verificar "lista leitores" (listarUtilizadores admin e == Right [(1,"Ana Silva","ana"),(2,"Pedro Costa","pedro")])
      verificar "leitor nao lista" (falha SemPermissao (listarUtilizadores ana e))
      verificar "admin edita leitor" (case editarUtilizador admin 2 "Novo" e of
        Right n -> fmap nome (procurarUtilizador 2 (utilizadores n)) == Just "Novo"
        Left _ -> False)
      verificar "admin protegido" (falha ContaAdministradorProtegida (removerUtilizador admin 3 e))
      verificar "leitor com requisicao protegido" (falha UtilizadorComRequisicoesAtivas (removerUtilizador admin 1 e))
      verificar "remocao invalida sessao" (case removerUtilizador admin 2 e of
        Right n -> falha CredenciaisInvalidas (requisitar pedro 1 n)
        Left _ -> False)
      verificar "leitor nao remove conta" (falha SemPermissao (removerUtilizador ana 2 e))
      verificar "admin nao requisita" (falha SemPermissao (requisitar admin 1 e))
      verificar "livro indisponivel" (falha LivroIndisponivel (requisitar ana 2 e))
      verificar "requisicao e devolucao" (case requisitar ana 1 e of
        Right n -> fmap disponivel (procurarLivro 1 (catalogo n)) == Just False &&
          falha LivroIndisponivel (requisitar pedro 1 n) &&
          (case devolver ana 1 n of
            Right f -> fmap disponivel (procurarLivro 1 (catalogo f)) == Just True
            Left _ -> False)
        Left _ -> False)
      verificar "devolucao alheia" (falha SemRequisicaoAtiva (devolver pedro 2 e))
      verificar "historico proprio" (minhasRequisicoes ana e == Right requisicoesExemplo)
      verificar "historico admin" (listarRequisicoes admin e == Right requisicoesExemplo)
      verificar "historico geral negado" (falha SemPermissao (listarRequisicoes ana e))
      verificar "estatisticas" (estatisticas admin e == Right (Estatisticas 4 3 1 2))
      verificar "estatisticas vazias" (estatisticas admin (e { catalogo = [], requisicoes = [] }) == Right (Estatisticas 0 0 0 2))
      verificar "estatisticas negadas" (falha SemPermissao (estatisticas ana e))
      verificar "pesquisa generica" (length (pesquisarPor autor "saramago" livrosExemplo) == 2)
    _ -> error "Falha nos logins de exemplo"
  putStrLn "Todos os testes passaram."
