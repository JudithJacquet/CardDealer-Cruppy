#include <cstring>

#include "DiagnosticPins.h"
#include "Diagnostics.h"

namespace diagnostics {
namespace {

constexpr uint8_t kSyncByte = 0x05;
constexpr uint8_t kMasterAddress = 0xFF;
constexpr uint8_t kGstat = 0x01;
constexpr uint8_t kIfcnt = 0x02;
constexpr uint8_t kIoin = 0x06;
constexpr uint8_t kChopconf = 0x6C;
constexpr uint8_t kDrvStatus = 0x6F;
constexpr uint8_t kTmc2209Version = 0x21;
constexpr unsigned long kResponseTimeoutMs = 20;

uint8_t calculateCrc(const uint8_t* bytes, size_t size) {
    uint8_t crc = 0;
    for (size_t i = 0; i < size; ++i) {
        uint8_t byte = bytes[i];
        for (unsigned bit = 0; bit < 8; ++bit) {
            const bool mix = ((crc >> 7) ^ (byte & 1u)) != 0;
            crc = static_cast<uint8_t>(crc << 1);
            if (mix) {
                crc ^= 0x07;
            }
            byte >>= 1;
        }
    }
    return crc;
}

bool readRegister(uint8_t node, uint8_t address, uint32_t& value) {
    for (int pending = Serial2.available(); pending > 0; --pending) {
        Serial2.read();
    }
    uint8_t request[] = {kSyncByte, node, address, 0};
    request[3] = calculateCrc(request, 3);
    if (Serial2.write(request, sizeof(request)) != sizeof(request)) {
        return false;
    }

    // RX recibe el eco del master y la respuesta del driver por la misma línea.
    uint8_t reply[8];
    size_t used = 0;
    const unsigned long start = millis();
    while (millis() - start < kResponseTimeoutMs) {
        const int byte = Serial2.read();
        if (byte < 0) {
            delay(1);
            continue;
        }
        reply[used++] = static_cast<uint8_t>(byte);
        if (used != sizeof(reply)) {
            continue;
        }
        if (reply[0] == kSyncByte && reply[1] == kMasterAddress && reply[2] == address &&
            calculateCrc(reply, 7) == reply[7]) {
            value = (static_cast<uint32_t>(reply[3]) << 24) |
                    (static_cast<uint32_t>(reply[4]) << 16) |
                    (static_cast<uint32_t>(reply[5]) << 8) | reply[6];
            return true;
        }
        std::memmove(reply, reply + 1, sizeof(reply) - 1);
        --used;
    }
    return false;
}

void printRegister(uint8_t node, uint8_t address, const char* label) {
    uint32_t value = 0;
    if (!readRegister(node, address, value)) {
        Serial.printf("TMC2209 %s: sin respuesta valida\n", label);
        return;
    }
    Serial.printf("TMC2209 %s = 0x%08lX\n", label, static_cast<unsigned long>(value));
    if (address == kGstat) {
        Serial.printf("GSTAT reset=%u drv_err=%u uv_cp=%u\n", static_cast<unsigned>(value & 1u),
                      static_cast<unsigned>((value >> 1) & 1u),
                      static_cast<unsigned>((value >> 2) & 1u));
    }
}

}  // namespace

void printTmc2209() {
    if (digitalRead(pins::kStepperEnable) != HIGH) {
        Serial.println("TMC2209: GPIO14 lee LOW. Mantener VM desconectada y revisar ENN");
        return;
    }
    Serial2.begin(115200, SERIAL_8N1, pins::kStepperUartRx, pins::kStepperUartTx);
    for (uint8_t node = 0; node < 4; ++node) {
        uint32_t ioin = 0;
        if (!readRegister(node, kIoin, ioin) || (ioin >> 24) != kTmc2209Version) {
            continue;
        }
        Serial.printf("TMC2209: UART confirmado, direccion=%u, IOIN=0x%08lX, ENN=%s\n",
                      static_cast<unsigned>(node), static_cast<unsigned long>(ioin),
                      (ioin & 1u) != 0 ? "HIGH" : "LOW");
        if ((ioin & 1u) == 0) {
            Serial.println("TMC2209: el driver lee ENN en LOW. Revisar el cableado con VM desconectada");
            Serial2.end();
            return;
        }
        printRegister(node, kIfcnt, "IFCNT");
        printRegister(node, kGstat, "GSTAT");
        printRegister(node, kChopconf, "CHOPCONF");
        printRegister(node, kDrvStatus, "DRV_STATUS");
        Serial2.end();
        return;
    }
    Serial2.end();
    Serial.println("TMC2209: sin respuesta IOIN valida en direcciones 0 a 3");
}

}  // namespace diagnostics
