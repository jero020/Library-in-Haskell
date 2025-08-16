import Data.Time.Clock
import Data.Time.Format
import System.IO
import Data.List
import Data.Maybe
import System.Directory (doesFileExist)

-- Definición del tipo de datos
data Libro = Libro
    { idLibro   :: String
    , titulo    :: String
    , prestamista :: String
    , prestamo  :: UTCTime
    , devolucion :: Maybe UTCTime
    } deriving (Read, Show)

-- Nombre del archivo para persistencia
archivoLibros :: FilePath
archivoLibros = "libros.txt"

-- Función para guardar la lista en archivo
guardarLibros :: [Libro] -> IO ()
guardarLibros libros = writeFile archivoLibros (show libros)

-- Función para cargar la lista desde archivo
cargarLibros :: IO [Libro]
cargarLibros = do
    existe <- doesFileExist archivoLibros
    if existe
        then do
            contenido <- readFile archivoLibros
            let libros = read contenido
            -- Forzamos la evaluación de 'libros' para que el contenido del archivo
            -- se lea completamente y el manejador de archivo se cierre (evitando bloqueos).
            libros `seq` return libros
        else return []

-- Registrar préstamo
registrarPrestamo :: [Libro] -> IO [Libro]
registrarPrestamo libros = do
    putStrLn "Ingrese el ID del libro:"
    idB <- getLine

    -- Validar que no exista un libro con el mismo ID y que esté actualmente prestado
    let libroExistente = find (\l -> idLibro l == idB && isNothing (devolucion l)) libros

    case libroExistente of
        Just _ -> do
            putStrLn "Error: Ya existe un libro con ese ID que está actualmente prestado."
            return libros -- Devolver la lista original sin cambios
        Nothing -> do
            putStrLn "Ingrese el título del libro:"
            tituloB <- getLine
            putStrLn "Ingrese el nombre del prestamista:"
            nombrePrestamista <- getLine
            ahora <- getCurrentTime
            let nuevoLibro = Libro idB tituloB nombrePrestamista ahora Nothing
            let nuevosLibros = nuevoLibro : libros
            guardarLibros nuevosLibros
            putStrLn "Préstamo registrado con éxito."
            return nuevosLibros

-- Registrar devolución
registrarDevolucion :: [Libro] -> IO [Libro]
registrarDevolucion libros = do
    putStrLn "Ingrese el ID del libro a devolver:"
    idB <- getLine
    ahora <- getCurrentTime
    let nuevosLibros = map (\l -> if idLibro l == idB then l { devolucion = Just ahora } else l) libros
    guardarLibros nuevosLibros
    putStrLn "Devolución registrada."
    return nuevosLibros

-- Buscar libro por ID
buscarPorID :: [Libro] -> IO ()
buscarPorID libros = do
    putStrLn "Ingrese el ID a buscar:"
    idB <- getLine
    let resultado = find (\l -> idLibro l == idB && isNothing (devolucion l)) libros
    case resultado of
        Just l  -> putStrLn $ "Libro encontrado: " ++ show l
        Nothing -> putStrLn "No se encontró el libro o ya fue devuelto."

-- Calcular duración del préstamo
calcularDuracion :: Libro -> IO ()
calcularDuracion libro = do
    case devolucion libro of
        Just dev -> putStrLn $ "Duración: " ++ show (diffUTCTime dev (prestamo libro)) ++ " segundos"
        Nothing  -> do
            ahora <- getCurrentTime
            putStrLn $ "Duración actual: " ++ show (diffUTCTime ahora (prestamo libro)) ++ " segundos"

-- Listar libros prestados
listarPrestados :: [Libro] -> IO ()
listarPrestados libros = do
    let prestados = filter (isNothing . devolucion) libros
    if null prestados
        then putStrLn "No hay libros prestados."
        else mapM_ print prestados
-- Menú principal
menu :: [Libro] -> IO ()
menu libros = do
    putStrLn "\n--- Menú Biblioteca ---"
    putStrLn "1. Registrar préstamo"
    putStrLn "2. Registrar devolución"
    putStrLn "3. Buscar libro por ID"
    putStrLn "4. Listar libros prestados"
    putStrLn "5. Salir"
    opcion <- getLine
    case opcion of
        "1" -> registrarPrestamo libros >>= menu
        "2" -> registrarDevolucion libros >>= menu
        "3" -> buscarPorID libros >> menu libros
        "4" -> listarPrestados libros >> menu libros
        "5" -> putStrLn "Saliendo..."
        _   -> putStrLn "Opción no válida" >> menu libros

-- Función principal
main :: IO ()
main = do
    libros <- cargarLibros
    menu libros

  