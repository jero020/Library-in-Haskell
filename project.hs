import Data.Time.Clock
import Data.Time.Format
import Data.Time.Format (defaultTimeLocale)
import System.IO
import Data.List
import Data.Maybe
import Data.Time.Calendar (addDays)
import Data.Time.Clock (UTCTime(..), getCurrentTime, utctDay)
import System.Directory (doesFileExist)
import Data.Char (isAlpha, isDigit, isSpace)

-- Definición del tipo de datos
data Libro = Libro
    { idLibro   :: String
    , titulo    :: String
    , nombrePrestamista :: String
    , prestamo  :: UTCTime
    , fechaDevolucion :: UTCTime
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
            let libros = case reads contenido of
                            [(ls, "")] -> ls
                            _          -> []
            libros `seq` return libros
        else return []

-- Registrar préstamo 
registrarPrestamo :: [Libro] -> IO [Libro]
registrarPrestamo libros = do
    putStrLn "Ingrese el ID del libro:"
    idB <- getLine
    if idB == "" || all isSpace idB || not (any isDigit idB)
        then do
            putStrLn "Error: El ID del libro no puede estar vacío y debe contener numeros."
            return libros
        else do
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
                    if null nombrePrestamista || all isSpace nombrePrestamista || not (any isAlpha nombrePrestamista)
                        then do
                            putStrLn "Error: El nombre del prestamista no puede estar vacío."
                            return libros
                        else if all isDigit tituloB
                            then do
                                putStrLn "Error: El título del libro no puede ser un número."
                                return libros
                            else do
                                    tiempoActual <- getCurrentTime
                                    let fechaDev = UTCTime (addDays 7 (utctDay tiempoActual)) (utctDayTime tiempoActual)
                                    let nuevoLibro = Libro idB tituloB nombrePrestamista tiempoActual fechaDev Nothing
                                    let nuevosLibros = nuevoLibro : libros
                                    guardarLibros nuevosLibros
                                    putStrLn $ "Préstamo registrado con éxito. Fecha de devolución: " ++ formatearFecha fechaDev
                                    return nuevosLibros
    

-- Registrar devolución
registrarDevolucion :: [Libro] -> IO [Libro]
registrarDevolucion libros = do
    putStrLn "Ingrese el ID del libro a devolver:"
    idB <- getLine
    let libroBuscado = find (\l -> idLibro l == idB) libros
    case libroBuscado of
        Nothing -> do
            putStrLn "Error: No existe un libro con ese ID."
            return libros
        Just libro ->
            case devolucion libro of
                Just _ -> do
                    putStrLn "Error: El libro ya ha sido devuelto."
                    return libros
                Nothing -> do
                    tiempoActual <- getCurrentTime
                    let nuevosLibros = map (\l -> if idLibro l == idB then l { devolucion = Just tiempoActual } else l) libros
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
        Just l  -> putStrLn $ "Libro encontrado: " ++ formatearLibro l
        Nothing -> putStrLn "No se encontró el libro."

-- Calcular duración del préstamo
calcularDuracion :: Libro -> IO ()
calcularDuracion libro = do
    case devolucion libro of
        Just dev -> putStrLn $ "Duración: " ++ show (diffUTCTime dev (prestamo libro)) ++ " segundos"
        Nothing  -> do
            tiempoActual <- getCurrentTime
            putStrLn $ "Duración actual: " ++ show (diffUTCTime tiempoActual (prestamo libro)) ++ " segundos"

-- Listar libros prestados
formatearLibro :: Libro -> String
formatearLibro libro = "ID: " ++ idLibro libro
    ++ ", Título: " ++ titulo libro
    ++ ", Prestamista: " ++ nombrePrestamista libro
    ++ ", Fecha de préstamo: " ++ formatearFecha (prestamo libro)
    ++ ", Fecha limite de devolución: " ++ formatearFecha (fechaDevolucion libro)
formatearFecha = formatTime defaultTimeLocale "%Y-%m-%d %H:%M:%S"

listarPrestados :: [Libro] -> IO ()
listarPrestados libros = do
    let prestados = filter (isNothing . devolucion) libros
    if null prestados
        then putStrLn "No hay libros prestados."
        else mapM_ (putStrLn . formatearLibro) prestados


-- Menú principal
menu :: [Libro] -> IO ()
menu libros = do
    putStrLn "\n--- Menú Biblioteca ---"
    putStrLn "1. Registrar préstamo"
    putStrLn "2. Registrar devolución"
    putStrLn "3. Buscar libro por ID"
    putStrLn "4. Listar libros prestados"
    putStrLn "5. Salir\n"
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

  