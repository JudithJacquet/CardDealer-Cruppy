# Instrucciones para Codex — CardDealer

## Rol

Trabajás dentro del proyecto CardDealer. Implementá únicamente el alcance solicitado. No inventes requisitos de hardware ni cambies decisiones arquitectónicas aprobadas.

## Reglas generales

1. Antes de modificar archivos, inspeccioná la estructura y los documentos relevantes.
2. Explicá brevemente el plan antes de cambios grandes.
3. Preferí cambios pequeños, modulares y verificables.
4. Ejecutá las pruebas y compilaciones pertinentes después de modificar código.
5. No declares una prueba exitosa si no fue ejecutada.
6. Documentá decisiones, supuestos y limitaciones.
7. No añadas dependencias sin justificar su necesidad.
8. No dupliques lógica de dominio entre Flutter y firmware.

## Arquitectura móvil

- Flutter + Dart.
- Very Good Architecture: Presentation, Business Logic, Repository y Data.
- Organización por features.
- BLoC/Cubit para gestión de estado.
- La UI no debe conocer UUID, características GATT ni detalles de serialización BLE.
- La capa Repository expone operaciones de dominio y abstrae el cliente BLE.
- Mantener desacoplado el cliente BLE para permitir sustituir el plugin si la PoC revela incompatibilidades.
- No elegir ni fijar todavía el plugin Flutter BLE sin comprobar Notify/Indicate, pairing y reconexión en iOS y Android.

## Firmware

- Placa objetivo: ESP32 DevKit 38 pines con módulo ESP32-WROOM-32D.
- Framework previsto: Arduino C++ sobre PlatformIO.
- BLE previsto: NimBLE-Arduino.
- Mantener separados protocolo, controlador/HFSM, transporte BLE y hardware.
- No bloquear el loop ni las tareas de control con operaciones BLE, logs o esperas largas.
- No inventar pines, sensores, parámetros mecánicos ni condiciones de seguridad.

## Protocolo BLE

- La especificación BLE v1.0 y su diccionario son la referencia de diseño.
- No cambiar UUID, estructura de tramas, límite de 20 bytes, request_id, contadores, SYNC, comandos o seguridad sin aprobación explícita.
- Antes de implementar un comando, verificar que sus códigos, parámetros y rangos estén definidos.
- La respuesta GATT Write Response no equivale al ACK/NACK de aplicación.
- ACK indica aceptación de la solicitud, no finalización física.
- No reintentar automáticamente movimientos cuando se pierde una respuesta; recuperar el estado según el protocolo.
- Registrar cualquier contradicción encontrada entre documentos y código; no resolverla silenciosamente.

## CI/CD

- GitHub Actions debe tener permisos mínimos (`contents: read`) salvo necesidad demostrada.
- No usar `pull_request_target` para ejecutar código de pull requests.
- Los workflows iniciales no deben requerir secretos.
- iOS se compila en macOS con `--no-codesign`; el IPA resultante es unsigned.
- No afirmar que un IPA unsigned está listo para instalar.
- La integración de firma AppDB queda pendiente de validar con el flujo exacto del usuario.
- Nunca incluir credenciales, certificados o perfiles de firma en el repositorio.

## Idioma y estilo

- Conversación y documentación explicativa en español.
- Código, clases, métodos, variables y nombres de archivos en inglés.
- Nombres descriptivos y consistentes.
- Comentarios solo cuando aclaren decisiones no obvias.
