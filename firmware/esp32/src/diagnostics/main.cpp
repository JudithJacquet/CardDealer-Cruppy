#include <Arduino.h>
#include <cstring>

#include "DiagnosticPins.h"
#include "Diagnostics.h"

namespace {

constexpr unsigned long kSerialBaudRate = 115200;
char commandLine[32];
size_t commandSize = 0;
bool commandTooLong = false;

void printHelp() {
    Serial.println("HELP | STATUS | SENSORS | I2C | AS5600 | TMC");
    Serial.println("BUZZER ON | BUZZER OFF | BUZZER TEST. Para configurar, usar BUZZER");
    Serial.println("Pendientes: IMU | TMC_INIT | MOTOR R1-R4 | STEPPER");
}

void handleCommand(const char* command) {
    using namespace diagnostics;
    if (std::strcmp(command, "HELP") == 0) {
        printHelp();
    } else if (std::strcmp(command, "STATUS") == 0) {
        Serial.println("Diagnostico de banco. Motores en reposo y TMC2209 de solo lectura");
        Serial.printf("GPIO14 ENN = %s\n", digitalRead(pins::kStepperEnable) == HIGH ? "HIGH" : "LOW");
        Serial.println("El estado de VM se verifica en el banco");
    } else if (std::strcmp(command, "SENSORS") == 0) {
        printInputs();
    } else if (std::strcmp(command, "I2C") == 0) {
        startI2cScan();
    } else if (std::strcmp(command, "AS5600") == 0) {
        printAs5600();
    } else if (std::strcmp(command, "TMC") == 0) {
        printTmc2209();
    } else if (std::strcmp(command, "IMU") == 0) {
        Serial.println("IMU pendiente: identificar el modelo. I2C solo informa direcciones");
    } else if (std::strcmp(command, "TMC_INIT") == 0 || std::strcmp(command, "STEPPER") == 0) {
        Serial.println("TMC2209/NEMA 17 pendientes: validar Rsense, corriente y limites de banco");
    } else if (std::strncmp(command, "MOTOR R", 7) == 0 && std::strlen(command) == 8 &&
               command[7] >= '1' && command[7] <= '4') {
        Serial.println("N20 pendiente: validar alimentacion, limite de corriente y limites de banco");
    } else if (std::strcmp(command, "BUZZER") == 0 || std::strncmp(command, "BUZZER ", 7) == 0) {
        handleBuzzerCommand(command);
    } else {
        Serial.println("Comando desconocido. Usar HELP");
    }
}

void readSerial() {
    const int available = Serial.available();
    for (int i = 0; i < available; ++i) {
        const int byte = Serial.read();
        if (byte < 0) {
            break;
        }
        if (byte == '\r' || byte == '\n') {
            if (commandTooLong) {
                Serial.println("Comando demasiado largo o invalido");
            } else if (commandSize != 0) {
                commandLine[commandSize] = '\0';
                handleCommand(commandLine);
            }
            commandSize = 0;
            commandTooLong = false;
        } else if (commandSize == sizeof(commandLine) - 1 || byte < ' ' || byte > '~') {
            commandTooLong = true;
        } else if (!commandTooLong) {
            commandLine[commandSize++] = static_cast<char>(byte);
        }
    }
}

}  // namespace

void setup() {
    diagnostics::initializeActuators();
    diagnostics::initializeInputs();
    diagnostics::initializeBuzzer();
    Serial.begin(kSerialBaudRate);
    Serial.println("CardDealer: inicializacion de diagnostico completa");
    if (digitalRead(diagnostics::pins::kStepperEnable) != HIGH) {
        Serial.println("ENN no lee HIGH. Mantener VM desconectada");
    }
    printHelp();
}

void loop() {
    diagnostics::updateBuzzer();
    readSerial();
    diagnostics::updateI2cScan();
    delay(1);
}
