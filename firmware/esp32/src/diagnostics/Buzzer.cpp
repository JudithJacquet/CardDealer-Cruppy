#include <cstring>

#include "DiagnosticPins.h"
#include "Diagnostics.h"

namespace diagnostics {
namespace {

constexpr unsigned long kTestPhaseMs = 120;
constexpr unsigned long kTestPhaseCount = 3;
bool configured = false;
bool activeHigh = false;
bool testRunning = false;
unsigned long testStartMs = 0;
unsigned long testPhase = 0;

void setBuzzer(bool on) {
    digitalWrite(pins::kBuzzer, on == activeHigh ? HIGH : LOW);
}

void printBuzzerHelp() {
    Serial.println("Buzzer activo confirmado: BUZZER CONFIG ACTIVE HIGH o BUZZER CONFIG ACTIVE LOW");
    Serial.println("BUZZER ON | BUZZER OFF | BUZZER TEST");
}

}  // namespace

void initializeBuzzer() {
    // La polaridad del módulo debe confirmarse antes de accionar GPIO15.
    pinMode(pins::kBuzzer, INPUT);
}

void handleBuzzerCommand(const char* command) {
    const bool configureHigh = std::strcmp(command, "BUZZER CONFIG ACTIVE HIGH") == 0;
    const bool configureLow = std::strcmp(command, "BUZZER CONFIG ACTIVE LOW") == 0;
    if (configureHigh || configureLow) {
        testRunning = false;
        activeHigh = configureHigh;
        setBuzzer(false);
        pinMode(pins::kBuzzer, OUTPUT);
        configured = true;
        Serial.printf("BUZZER: activo en %s, salida apagada\n", activeHigh ? "HIGH" : "LOW");
        return;
    }

    const bool turnOn = std::strcmp(command, "BUZZER ON") == 0;
    const bool turnOff = std::strcmp(command, "BUZZER OFF") == 0;
    const bool startTest = std::strcmp(command, "BUZZER TEST") == 0;
    if (!turnOn && !turnOff && !startTest) {
        printBuzzerHelp();
        return;
    }
    if (!configured) {
        Serial.println("BUZZER: GPIO15 en entrada. Confirmar tipo activo y polaridad primero");
        printBuzzerHelp();
        return;
    }

    testRunning = startTest;
    if (testRunning) {
        testStartMs = millis();
        testPhase = 0;
        setBuzzer(true);
        Serial.println("BUZZER: prueba iniciada");
    } else {
        setBuzzer(turnOn);
        Serial.printf("BUZZER: %s\n", turnOn ? "encendido" : "apagado");
    }
}

void updateBuzzer() {
    if (!testRunning) {
        return;
    }
    const unsigned long phase = (millis() - testStartMs) / kTestPhaseMs;
    if (phase >= kTestPhaseCount) {
        setBuzzer(false);
        testRunning = false;
        Serial.println("BUZZER: prueba terminada, salida apagada");
    } else if (phase != testPhase) {
        testPhase = phase;
        setBuzzer(phase % 2 == 0);
    }
}

}  // namespace diagnostics
