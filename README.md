# CRUD de Mascotas con SQLite en Flutter 🐾

Este proyecto es una aplicación móvil desarrollada en Flutter que implementa un sistema CRUD (Crear, Leer, Actualizar y Eliminar) para la gestión de una veterinaria o registro local de mascotas utilizando SQLite como motor de base de datos, con una interfaz visual moderna (Soft UI/Glassmorphism).

## Arquitectura de la Aplicación

La aplicación está diseñada siguiendo una arquitectura limpia estructurada en capas, lo que permite separar la lógica de negocio de la interfaz de usuario y facilitar el mantenimiento del código.

```mermaid
flowchart TD
    subgraph Presentacion [Capa de Presentacion - UI]
        ML[MascotaListPage]
        MF[MascotaForm]
    end

    subgraph Logica [Capa de Servicios - Logica de Negocio]
        MS[MascotaService]
        DB[DBHelper]
    end

    subgraph Modelos [Capa de Modelos - Datos]
        M[Mascota Model]
    end

    subgraph BD [Base de Datos Local]
        SQL[(SQLite: mascotas)]
    end

    %% Flujos e interacciones
    ML -->|Navega / Pasa datos| MF
    ML -->|Consulta datos / Elimina| MS
    MF -->|Guarda / Actualiza mascota| MS
    
    MS -->|Serializa / Deserializa| M
    MS -->|Usa conexion de| DB
    MS -->|Ejecuta operaciones CRUD| SQL
    DB -->|Crea tablas / Ejecuta migraciones| SQL
```

### Capa de Modelos (Models)
* **mascota.dart**: Define la clase de datos `Mascota`. Se encarga de la representación del modelo de dominio y contiene los métodos de serialización (`toMap`) y deserialización (`fromMap`) necesarios para interactuar con la base de datos SQLite. Almacena campos como nombre, especie, raza, edad y peso.

### Capa de Servicios (Services)
* **db_helper.dart**: Gestor de la conexión con SQLite. Se encarga de la inicialización de la base de datos, configuración de la factoría de base de datos según la plataforma (móvil, web o escritorio con `sqflite_common_ffi`) y manejo de esquemas de tablas. Incluye control de versiones y migración.
* **mascota_service.dart**: Contiene la lógica de acceso a datos (DAO). Implementa métodos asíncronos para realizar las operaciones CRUD (insertar, consultar, actualizar, borrar) en la tabla de mascotas.

### Capa de Presentación (Pages)
* **mascota_list.dart**: Interfaz principal que muestra todas las mascotas. Implementa un diseño premium con avatares dinámicos basados en emojis, tarjetas estilizadas, y filtrado dinámico mediante una barra de búsqueda por texto.
* **mascota_form.dart**: Formulario especializado en el registro y edición de mascotas, equipado con validaciones de campos obligatorios y un diseño visual muy limpio.

---

## Estructura del Proyecto

El código fuente está organizado dentro del directorio `lib` de la siguiente manera:

```text
lib/
├── main.dart                  # Punto de entrada de la aplicación y configuración del tema Premium
├── models/
│   └── mascota.dart           # Estructura de datos de la Mascota
├── services/
│   ├── db_helper.dart         # Inicialización y control de versiones de SQLite
│   └── mascota_service.dart   # Consultas y transacciones de base de datos
└── pages/
    ├── mascota_list.dart      # Pantalla principal y controles de búsqueda
    └── mascota_form.dart      # Pantalla de creación y edición de mascotas
```

---

## Funcionamiento de la Aplicación

### Persistencia Local con SQLite
La aplicación utiliza la base de datos local `user_database.db`. Al iniciarse por primera vez (o tras una actualización), el `DBHelper` crea la tabla `mascotas` (versión 3) con la siguiente estructura:
* `id` (Entero, Clave Primaria Autoincremental)
* `nombre` (Texto, No Nulo)
* `especie` (Texto, No Nulo)
* `raza` (Texto, Nulo permitido)
* `edad` (Entero, Nulo permitido)
* `peso` (Real, Nulo permitido)

Si se detecta una versión anterior de la base de datos (por ejemplo, con la antigua tabla `contacts`), se ejecuta un proceso de migración automática mediante `onUpgrade` para eliminar tablas viejas y crear la nueva tabla `mascotas`.

### Operaciones del CRUD
1. **Creación (Create)**: A través del formulario se recopilan los datos de la mascota. Al presionar registrar, se valida el formulario y se envía a `MascotaService.createMascota()`, que retorna el registro creado con su ID autogenerado.
2. **Lectura (Read)**:
   * Al cargar la pantalla principal, se recuperan todos los registros.
   * La búsqueda filtra localmente los resultados basándose en el nombre, especie o raza.
3. **Actualización (Update)**:
   * El formulario se reutiliza en modo edición precargando los datos de la mascota seleccionada.
4. **Eliminación (Delete)**: Se presenta un cuadro de diálogo nativo estilizado para confirmar la eliminación del registro al presionar el botón de basura en la lista. Tras la confirmación, se invoca a `MascotaService.deleteMascota()` y se actualiza la lista en pantalla.

---

## Requisitos de Ejecución

Para compilar y ejecutar este proyecto de manera local, asegúrese de tener instalado:
* Flutter SDK (Versión 3.12.1 o superior recomendada)
* Modo Desarrollador activado en Windows (Si compila para Escritorio, para permitir Symlinks)
* Herramientas de compilación para la plataforma destino (Android Studio, Xcode, o Visual Studio C++ build tools)

### Pasos para iniciar:
1. Asegúrese de clonar o mover el repositorio a una **ruta sin espacios en blanco** (ej: `D:\Proyectos\crud_sqlite-main`).
2. Obtener las dependencias ejecutando:
   ```bash
   flutter pub get
   ```
3. Ejecutar la aplicación en el dispositivo o emulador seleccionado:
   ```bash
   flutter run
   ```
