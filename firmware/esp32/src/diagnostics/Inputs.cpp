#include <Wire.h>

#include "DiagnosticPins.h"
#include "Diagnostics.h"

namespace diagnostics {
namespace {

struct DigitalInput {
    uint8_t pin;
    const char* name;
};

constexpr DigitalInput kDigitalInputs[] = {
    {pins::kHopperLeft, "TCRT5000 tolva izquierda"},
    {pins::kHopperRight, "TCRT5000 tolva derecha"},
    {pins::kReservoir, "TCRT5000 deposito"},
    {pins::kCardLeft, "DAOKAI carta izquierda"},
    {pins::kCardRight, "DAOKAI carta derecha"},
    {pins::kLimitSwitch, "Final de carrera S8"},
};

constexpr uint8_t kAs5600Address = 0x36;
constexpr uint8_t kAs5600Status = 0x0B;
constexpr uint8_t kFirstI2cAddress = 0x08;
constexpr uint8_t kLastI2cAddress = 0x77;
bool i2cReady = false;
uint8_t nextScanAddress = 0;
unsigned deviceCount = 0;

bool initializeI2c() {
    if (!i2cReady) {
        i2cReady = Wire.begin(pins::kI2cSda, pins::kI2cScl, 100000);
        if (i2cReady) {
            Wire.setTimeOut(20);
        } else {
            Serial.println("I2C: no se pudo inicializar el bus");
        }
    }
    return i2cReady;
}

}  // namespace

void initializeInputs() {
    for (const auto& input : kDigitalInputs) {
        pinMode(input.pin, INPUT);
    }
    pinMode(pins::kBatterySense, INPUT);
}

void printInputs() {
    for (const auto& input : kDigitalInputs) {
        Serial.printf("GPIO%u %s = %s\n", static_cast<unsigned>(input.pin), input.name,
                      digitalRead(input.pin) == HIGH ? "HIGH" : "LOW");
    }
    Serial.printf("GPIO%u VBAT_SENSE ADC = %u\n", static_cast<unsigned>(pins::kBatterySense),
                  static_cast<unsigned>(analogRead(pins::kBatterySense)));
}

void startI2cScan() {
    if (nextScanAddress != 0) {
        Serial.println("I2C: escaneo en curso");
        return;
    }
    if (initializeI2c()) {
        deviceCount = 0;
        nextScanAddress = kFirstI2cAddress;
        Serial.println("I2C: escaneando direcciones de 7 bits");
    }
}

void updateI2cScan() {
    if (nextScanAddress == 0) {
        return;
    }
    const uint8_t address = nextScanAddress++;
    Wire.beginTransmission(address);
    const uint8_t result = Wire.endTransmission();
    if (result == 0) {
        ++deviceCount;
        Serial.printf("I2C: respuesta en 0x%02X\n", static_cast<unsigned>(address));
    } else if (result != 2) {
        Serial.printf("I2C: error %u en 0x%02X. Escaneo interrumpido\n",
                      static_cast<unsigned>(result), static_cast<unsigned>(address));
        nextScanAddress = 0;
        return;
    }
    if (address == kLastI2cAddress) {
        nextScanAddress = 0;
        Serial.printf("I2C: %u direcciones con respuesta\n", deviceCount);
    }
}

void printAs5600() {
    if (nextScanAddress != 0) {
        Serial.println("AS5600: esperar el final del escaneo I2C");
        return;
    }
    if (!initializeI2c()) {
        return;
    }
    Wire.beginTransmission(kAs5600Address);
    Wire.write(kAs5600Status);
    if (Wire.endTransmission(false) != 0 ||
        Wire.requestFrom(kAs5600Address, static_cast<size_t>(3), true) != 3) {
        Serial.println("AS5600: sin lectura completa en 0x36");
        return;
    }
    const unsigned status = Wire.read();
    const unsigned high = Wire.read();
    const unsigned low = Wire.read();
    const unsigned raw = ((high & 0x0F) << 8) | low;
    Serial.printf("AS5600: RAW=%u, angulo del sensor=%.2f grados, MD=%u ML=%u MH=%u\n",
                  raw, raw * (360.0 / 4096.0), (status >> 5) & 1u,
                  (status >> 4) & 1u, (status >> 3) & 1u);
}

}  // namespace diagnostics
