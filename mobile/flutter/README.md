# Aplicación Flutter

Crear el proyecto Flutter en esta carpeta (la raíz del proyecto Flutter debe quedar aquí, con `pubspec.yaml`).

Arquitectura prevista:
- Presentation
- Business Logic (BLoC/Cubit)
- Repository
- Data

Organizar por features. Mantener el cliente BLE desacoplado de la UI y del dominio.

La elección del plugin BLE queda pendiente de una prueba de concepto en iOS y Android, especialmente para Notify/Indicate, bonding y reconexión.
