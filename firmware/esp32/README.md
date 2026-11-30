# Firmware ESP32

Placa objetivo: ESP32 DevKit de 38 pines con módulo ESP32-WROOM-32D.

El entorno predeterminado `esp32dev` selecciona la PoC BLE. El entorno `esp32-diagnostics` selecciona el diagnóstico independiente de `src/diagnostics/` y usa Arduino sin dependencias adicionales. `main.cpp` procesa el menú Serial, `Inputs.cpp` atiende las entradas y el bus I²C, `Tmc2209.cpp` realiza lecturas UART, `Actuators.cpp` deja los motores en reposo y `Buzzer.cpp` controla la prueba sonora.

## IntelliSense en VS Code

Abrir [CardDealer.code-workspace](../../CardDealer.code-workspace) con **Archivo > Abrir área de trabajo desde archivo**. El workspace conserva el acceso al repositorio y expone `firmware/esp32` como carpeta propia para que PlatformIO detecte su `platformio.ini` y configure los headers. Para editar `src/main.cpp`, seleccionar el entorno `esp32dev` en PlatformIO. Para editar el diagnóstico, seleccionar `esp32-diagnostics`.

Si persisten los subrayados después de que PlatformIO cargue el proyecto, usar `Ctrl+Shift+P` y ejecutar **PlatformIO: Rebuild IntelliSense Index**. [Configuración de dependencias de PlatformIO](https://docs.platformio.org/en/latest/librarymanager/dependencies.html)

## Pinout de diagnóstico

La tabla usa la numeración GPIO del ESP32. Las asignaciones provienen del mapa de banco aportado para esta etapa. Los documentos del repositorio identifican los mecanismos y sensores, pero no incluyen un esquema eléctrico del cableado. Las comprobaciones de banco siguen pendientes.

| GPIO | Señal | Uso en el diagnóstico |
|---|---|---|
| 36 | TCRT5000 tolva izquierda | Entrada digital sin pull-up interno |
| 39 | TCRT5000 tolva derecha | Entrada digital sin pull-up interno |
| 34 | TCRT5000 depósito | Entrada digital sin pull-up interno |
| 35 | VBAT_SENSE | Entrada ADC. Mostrar el valor bruto |
| 32 | DRV8871 R1 IN1 | LOW al iniciar |
| 33 | DRV8871 R1 IN2 | LOW al iniciar |
| 25 | DRV8871 R2 IN1 | LOW al iniciar |
| 26 | DRV8871 R2 IN2 | LOW al iniciar |
| 27 | DRV8871 R3 IN1 | LOW al iniciar. IN2 conectado físicamente a GND |
| 13 | DRV8871 R4 IN1 | LOW al iniciar. IN2 conectado físicamente a GND |
| 14 | TMC2209 ENN | `INPUT_PULLUP` al iniciar. HIGH deshabilita. LOW habilita |
| 4 | TMC2209 STEP | LOW al iniciar |
| 2 | TMC2209 DIR | Entrada en este diagnóstico. Pin de configuración de arranque |
| 17 | TMC2209 UART TX | A PDN_UART a través de 1 kΩ |
| 16 | TMC2209 UART RX | Directo al mismo nodo PDN_UART |
| 21 | I²C SDA | Bus compartido por AS5600 e IMU |
| 22 | I²C SCL | Bus compartido por AS5600 e IMU |
| 19 | DAOKAI carta izquierda | Entrada digital |
| 18 | DAOKAI carta derecha | Entrada digital |
| 5 | Libre | Sin configurar. Pin de configuración de arranque |
| 23 | Final de carrera S8 | Entrada digital |
| 15 | Señal del buzzer | Entrada al arrancar. Salida digital después de confirmar un módulo activo y su polaridad |

GPIO34, GPIO35, GPIO36 y GPIO39 son solo entradas y carecen de pull-up y pull-down internos. GPIO0, GPIO2, GPIO5, GPIO12 y GPIO15 son pines de configuración de arranque. GPIO6–11 están reservados para la memoria Flash. Verificar que el módulo conectado a DIR permita mantener GPIO2 bajo o flotante al entrar al cargador serial. Confirmar también el circuito del buzzer en GPIO15 y los niveles de las salidas de sensores y pull-ups de I²C respecto de la lógica de 3,3 V antes de conectar los módulos. [Datos del ESP32-WROOM-32D](https://documentation.espressif.com/esp32-wroom-32d_esp32-wroom-32u_datasheet_en.pdf) · [Selección del modo de arranque ESP32](https://docs.espressif.com/projects/esptool/en/latest/esp32/advanced-topics/boot-mode-selection.html)

## Arranque con VM desconectada

**Mantener VM desconectada durante encendido, reset y carga del firmware, hasta completar la inicialización.** Durante el reset, GPIO14 puede quedar flotante. El diagnóstico configura primero `pinMode(14, INPUT_PULLUP)` y usa el pull-up interno del ESP32. Esta etapa no requiere un pull-up externo. Verificar nivel HIGH en el pin ENN del módulo antes de considerar aplicar VM. Con ENN en HIGH, el TMC2209 mantiene deshabilitada su etapa de potencia. La lectura de GPIO14 y el mensaje del monitor son indicaciones de software. Mantener VM desconectada mientras se hagan las comprobaciones de lectura que no necesitan potencia. Si el módulo no responde por UART en esas condiciones, queda pendiente revisar su alimentación y esquema. [Datos del TMC2209](https://www.analog.com/media/en/technical-documentation/data-sheets/TMC2209_Datasheet_rev1.09.pdf)

Al iniciar, el diagnóstico fija en LOW las entradas controladas de los DRV8871. Con ambas entradas en LOW, el puente queda en alta impedancia. Confirmar el retorno común, la alimentación nominal de los N20 y el límite físico de corriente de cada módulo antes de habilitar pruebas de movimiento. [Datos del DRV8871](https://www.ti.com/lit/ds/symlink/drv8871.pdf)

## Monitor Serial

Usar 115200 baudios y terminar cada comando con CR o LF.

| Comando | Resultado |
|---|---|
| `HELP` | Lista comandos disponibles y los pendientes |
| `STATUS` | Muestra el estado del diagnóstico y la lectura de GPIO14. VM se verifica en el banco |
| `SENSORS` | Muestra HIGH/LOW de cada entrada digital y el valor bruto de VBAT_SENSE |
| `I2C` | Escanea direcciones de 7 bits e informa las que respondan |
| `AS5600` | Lee el ángulo bruto del sensor y sus indicadores magnéticos MD, ML y MH. El valor no se usa como posición del repartidor |
| `TMC` | Busca el TMC2209 en las direcciones UART 0–3 y valida cabecera, registro, CRC e identidad. Si lee ENN en HIGH, muestra IFCNT, GSTAT, CHOPCONF y DRV_STATUS |
| `BUZZER` | Muestra cómo configurar el módulo activo y lista los comandos |
| `BUZZER ON` | Enciende el buzzer activo por nivel digital hasta recibir `OFF` u otro comando de control del buzzer |
| `BUZZER OFF` | Apaga la salida y cancela una prueba en curso |
| `BUZZER TEST` | Ejecuta dos pulsos nominales de 120 ms, separados por 120 ms, y termina con la salida apagada |

El UART de banco usa 115200 8N1, VIO de 3,3 V y masa común. `TMC` solo envía solicitudes de lectura y tolera el eco del enlace de un hilo. Las lecturas no configuran corriente ni micropasos. `SENSORS` no presupone polaridad activa. La conversión de VBAT_SENSE a voltios requiere conocer el divisor y verificar el máximo en GPIO35. [Datos del AS5600 publicados por ams OSRAM](https://s3.amazonaws.com/snapeda/datasheet/AS5600_Ams_AG.pdf)

### Buzzer en GPIO15

Alimentar el módulo según su ficha, compartir GND y comprobar que su entrada de señal sea compatible con la lógica de 3,3 V del ESP32. GPIO15 es una señal de control. La alimentación del buzzer se conecta según el módulo.

Espressif documenta un pull-up débil en GPIO15 (MTDO) durante el reset. Un nivel bajo puede suprimir los mensajes de la ROM y cambiar la temporización de SDIO esclavo. Con el módulo identificado y conectado según su ficha, comprobar en banco que el ESP32 arranca y que el buzzer permanece apagado durante alimentación y reset. Si suena antes de la inicialización o cambia el arranque, revisar el circuito de entrada del módulo. El firmware deja GPIO15 en alta impedancia hasta configurar el buzzer. [Configuración de arranque del ESP32-WROOM-32D](https://documentation.espressif.com/esp32-wroom-32d_esp32-wroom-32u_datasheet_en.pdf)

Una vez confirmado un módulo **activo**, enviar `BUZZER CONFIG ACTIVE HIGH` si se enciende con HIGH, o `BUZZER CONFIG ACTIVE LOW` si se enciende con LOW. Esa orden configura la salida ya en su nivel de apagado. Después se pueden usar `ON`, `OFF` y `TEST` con el prefijo `BUZZER`. El monitor confirma cada cambio y el fin de la prueba. La configuración se pierde al resetear. El PWM y la selección de frecuencia quedan pendientes de confirmar un buzzer pasivo.

## Funciones pendientes

| Comando | Dato necesario para habilitarlo |
|---|---|
| `IMU` | Modelo y documentación del módulo. Una dirección I²C por sí sola no identifica el dispositivo |
| `TMC_INIT` y `STEPPER` | Fabricante y revisión exacta del módulo, tipo de sensado y Rsense real, corriente para el NEMA 17 nominal de 0,6 A/fase, micropasos y límites de velocidad, recorrido y tiempo. Verificar la comunicación y los registros iniciales antes de escribir |
| `MOTOR R1` a `MOTOR R4` | Alimentación y variante de los N20, límite de corriente de los módulos y límites de PWM y tiempo para pruebas individuales |

## Compilación y carga manual

Desde la raíz del repositorio, con VM desconectada:

```powershell
$pio = "$env:USERPROFILE\.platformio\penv\Scripts\pio.exe"
& $pio run --project-dir firmware/esp32 --environment esp32-diagnostics
& $pio run --project-dir firmware/esp32 --environment esp32-diagnostics --target upload
& $pio device monitor --project-dir firmware/esp32 --environment esp32-diagnostics
```
