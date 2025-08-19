# Sistema de Gestión de Préstamos de Biblioteca en Haskell

Este es un sencillo programa de consola escrito en Haskell para gestionar el préstamo y la devolución de libros en una biblioteca. Permite registrar nuevos préstamos, marcar libros como devueltos, buscar libros por su ID y listar todos los libros que se encuentran actualmente prestados.

Toda la información se guarda de forma persistente en un archivo `libros.txt`.

## Autores

- VELEZ ACOSTA, JERONIMO
- MANJARRES NEGRETTE, PABLO

## Características

- **Registrar Préstamo**: Añade un nuevo libro a la lista de préstamos, solicitando ID, título y nombre del prestamista. Valida que no se preste un libro con un ID que ya está en uso.
- **Registrar Devolución**: Marca un libro como devuelto, registrando la fecha y hora de la devolución.
- **Buscar por ID**: Busca un libro prestado por su identificador único.
- **Listar Libros Prestados**: Muestra una lista de todos los libros que aún no han sido devueltos.
- **Persistencia de Datos**: Guarda automáticamente el estado del sistema en el archivo `libros.txt` después de cada operación.

## Requisitos

Para compilar y ejecutar este proyecto, necesitarás:

- **GHC (Glasgow Haskell Compiler)**: El compilador estándar para Haskell.
- Las bibliotecas `time` y `directory`, que generalmente vienen incluidas con la Plataforma Haskell.

## Cómo Compilar y Ejecutar

1.  Abre una terminal en el directorio donde se encuentra el archivo `proyect.hs`.
2.  Compila el programa con el siguiente comando:

    ```bash
    ghc --make proyect.hs
    ```

3.  Una vez compilado, ejecuta el programa:

    - En Linux o macOS:
      ```bash
      ./proyect
      ```
    - En Windows:
      ```bash
      proyect.exe
      ```

Al ejecutarlo, se presentará un menú interactivo en la consola.

## Estructura del Código

- `data Libro`: Define la estructura de datos principal que almacena la información de cada libro prestado (ID, título, prestamista, fecha de préstamo y fecha de devolución).
- `guardarLibros` y `cargarLibros`: Son las funciones encargadas de la persistencia. Escriben y leen la lista de libros en el archivo `libros.txt` utilizando `show` y `read`. La carga es "estricta" (`seq`) para evitar problemas de bloqueo de archivos.
- `registrarPrestamo`, `registrarDevolucion`, etc.: Contienen la lógica de negocio para cada una de las operaciones del menú.
- `menu`: Es el bucle principal que muestra las opciones al usuario y gestiona la interacción.
- `main`: El punto de entrada del programa, que carga los datos iniciales y lanza el menú.

## Archivo de Datos (`libros.txt`)

El programa crea y gestiona automáticamente un archivo llamado `libros.txt` en el mismo directorio. Este archivo contiene la lista de todos los registros de libros en un formato legible por Haskell (derivado de la instancia `Read` y `Show` del tipo `Libro`).

### Ejemplo de Contenido

Así es como se ve la información dentro del archivo `libros.txt`:

```haskell
[Libro {idLibro = "101", titulo = "Cien Años de Soledad", prestamista = "Ana Garcia", prestamo = 2023-10-27 10:00:00 UTC, devolucion = Nothing}, Libro {idLibro = "102", titulo = "El Principito", prestamista = "Carlos Ruiz", prestamo = 2023-10-25 15:30:00 UTC, devolucion = Just 2023-10-26 11:00:00 UTC}]
```

**Nota**: Si realizas cambios en la estructura del `data Libro` (por ejemplo, añadiendo un nuevo campo), deberás borrar el archivo `libros.txt` existente para evitar errores de lectura.
