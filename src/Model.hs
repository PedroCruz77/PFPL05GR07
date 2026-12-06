module Model where

type IdLivro = Int
type IdUtilizador = Int

data Livro = Livro
  { idLivro :: IdLivro
  , titulo :: String
  , autor :: String
  , anoPublicacao :: Int
  , disponivel :: Bool
  } deriving (Show, Eq)

data Perfil = Administrador | Leitor deriving (Show, Eq)

adminUsername, adminPassword :: String
adminUsername = "admin"
adminPassword = "Admin123"

data Utilizador = Utilizador
  { idUtilizador :: IdUtilizador
  , nome :: String
  , username :: String
  , password :: String
  , perfil :: Perfil
  } deriving (Show, Eq)

data Requisicao = Requisicao
  { idRequisicao :: Int
  , livroId :: IdLivro
  , utilizadorId :: IdUtilizador
  , ativa :: Bool
  } deriving (Show, Eq)

type Biblioteca = [Livro]
type Utilizadores = [Utilizador]
type Requisicoes = [Requisicao]

-- Estado completo, atualizado sem efeitos secundarios.
data Estado = Estado
  { catalogo :: Biblioteca
  , utilizadores :: Utilizadores
  , requisicoes :: Requisicoes
  } deriving (Show, Eq)

data Erro = UtilizadorInexistente | LivroInexistente | LivroIndisponivel
  | SemRequisicaoAtiva | LivroDuplicado | UtilizadorDuplicado | DadosInvalidos
  | CredenciaisInvalidas | SemPermissao | UsernameDuplicado
  | LivroComRequisicaoAtiva | UtilizadorComRequisicoesAtivas | ContaAdministradorProtegida
  deriving (Show, Eq)

data Estatisticas = Estatisticas
  { totalLivros :: Int, totalDisponiveis :: Int, totalAtivas :: Int
  , totalUtilizadores :: Int } deriving (Show, Eq)
