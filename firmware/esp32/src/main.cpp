#include <Arduino.h>
#include <NimBLEDevice.h>
#include <esp_mac.h>

namespace {

constexpr char kServiceUuid[] = "89D2F87A-FE38-4192-B2E3-5B0D4935582B";
constexpr char kCommandUuid[] = "091B592E-20A7-443C-9640-EC10A3155152";
// Alternativa A de la sección 9. UUID de RESPONSE reutilizado para EVENTS y UUID temporal para CONTROL.
constexpr char kEventsUuid[] = "BF6ECC0E-81C8-4877-967B-ED1706AF0827";
constexpr char kControlUuid[] = "DF3E9056-2635-41EA-928E-FD33A24A75A2";
constexpr uint16_t kMaxValueLength = 20;
constexpr unsigned long kSerialBaudRate = 115200;

// Pruebas temporales de transporte BLE. N, I y sus respuestas son ajenos al protocolo v1.0.
constexpr uint8_t kNotifyPayload[] = "POC_NOTIFY_OK";
constexpr uint8_t kIndicatePayload[] = "POC_INDICATE_OK";
constexpr uint16_t kNotifySubscription = 0x0001;
constexpr uint16_t kIndicateSubscription = 0x0002;

struct PocLinkState {
    uint16_t eventsSubscription = 0;
    uint16_t controlSubscription = 0;
    bool indicationPending = false;
};

PocLinkState pocLink;

class ServerCallbacks final : public NimBLEServerCallbacks {
    void onConnect(NimBLEServer*, NimBLEConnInfo& info) override {
        Serial.printf("[BLE] Connected (handle=%u)\n",
                      static_cast<unsigned>(info.getConnHandle()));
    }

    void onDisconnect(NimBLEServer*, NimBLEConnInfo& info, int reason) override {
        pocLink = {};
        Serial.printf("[BLE] Disconnected (handle=%u, reason=%d)\n",
                      static_cast<unsigned>(info.getConnHandle()), reason);
    }
};

class EventsCallbacks final : public NimBLECharacteristicCallbacks {
    void onSubscribe(NimBLECharacteristic*, NimBLEConnInfo& info, uint16_t subscription) override {
        pocLink.eventsSubscription = subscription;
        Serial.printf("[BLE] EVENTS subscription (handle=%u, CCCD=0x%04X)\n",
                      static_cast<unsigned>(info.getConnHandle()), static_cast<unsigned>(subscription));
    }
};

class ControlCallbacks final : public NimBLECharacteristicCallbacks {
    void onSubscribe(NimBLECharacteristic*, NimBLEConnInfo& info, uint16_t subscription) override {
        pocLink.controlSubscription = subscription;
        Serial.printf("[BLE] CONTROL subscription (handle=%u, CCCD=0x%04X)\n",
                      static_cast<unsigned>(info.getConnHandle()), static_cast<unsigned>(subscription));
    }

    void onStatus(NimBLECharacteristic*, NimBLEConnInfo&, int code) override {
        if (code == BLE_HS_EDONE || code == BLE_HS_ETIMEOUT) {
            pocLink.indicationPending = false;
        }
    }
};

class CommandCallbacks final : public NimBLECharacteristicCallbacks {
public:
    CommandCallbacks(NimBLECharacteristic& events, NimBLECharacteristic& control)
        : events_(events), control_(control) {}

private:
    void onWrite(NimBLECharacteristic* characteristic, NimBLEConnInfo& info) override {
        const auto value = characteristic->getValue();
        constexpr char hexDigits[] = "0123456789ABCDEF";
        char payloadHex[2 * kMaxValueLength + 1] = {};
        for (size_t i = 0; i < value.size(); ++i) {
            const uint8_t byte = value.data()[i];
            payloadHex[2 * i] = hexDigits[byte >> 4];
            payloadHex[2 * i + 1] = hexDigits[byte & 0x0F];
        }
        Serial.printf("[BLE] COMMAND write (handle=%u, bytes=%u, hex=%s)\n",
                      static_cast<unsigned>(info.getConnHandle()),
                      static_cast<unsigned>(value.size()), payloadHex);

        if (value.size() != 1) {
            return;
        }
        const auto handle = info.getConnHandle();
        // El envío directo con connHandle en NimBLE no comprueba los bits del CCCD.
        switch (value.data()[0]) {
            case 'N':
                if ((pocLink.eventsSubscription & kNotifySubscription) == 0) {
                    Serial.println("[BLE] PoC EVENTS Notify skipped: not subscribed");
                } else if (!events_.notify(kNotifyPayload, sizeof(kNotifyPayload) - 1, handle)) {
                    Serial.println("[BLE] PoC EVENTS Notify could not be sent");
                }
                break;
            case 'I':
                if ((pocLink.controlSubscription & kIndicateSubscription) == 0) {
                    Serial.println("[BLE] PoC CONTROL Indicate skipped: not subscribed");
                } else if (pocLink.indicationPending) {
                    Serial.println("[BLE] PoC CONTROL Indicate skipped: confirmation pending");
                } else {
                    pocLink.indicationPending =
                        control_.indicate(kIndicatePayload, sizeof(kIndicatePayload) - 1, handle);
                    if (!pocLink.indicationPending) {
                        Serial.println("[BLE] PoC CONTROL Indicate could not be sent");
                    }
                }
                break;
        }
    }

    NimBLECharacteristic& events_;
    NimBLECharacteristic& control_;
};

ServerCallbacks serverCallbacks;
EventsCallbacks eventsCallbacks;
ControlCallbacks controlCallbacks;

}  // namespace

void setup() {
    Serial.begin(kSerialBaudRate);

    uint8_t mac[6];
    if (esp_read_mac(mac, ESP_MAC_BT) != ESP_OK) {
        Serial.println("[BLE] Could not read the Bluetooth MAC address");
        return;
    }

    char deviceName[sizeof("CardDealer-XXXX")];
    snprintf(deviceName, sizeof(deviceName), "CardDealer-%02X%02X",
             static_cast<unsigned>(mac[4]), static_cast<unsigned>(mac[5]));
    if (!NimBLEDevice::init(deviceName)) {
        Serial.println("[BLE] Could not initialize NimBLE");
        return;
    }

    auto* server = NimBLEDevice::createServer();
    server->setCallbacks(&serverCallbacks, false);
    server->advertiseOnDisconnect(true);

    auto* service = server->createService(kServiceUuid);
    auto* command = service->createCharacteristic(kCommandUuid, NIMBLE_PROPERTY::WRITE,
                                                   kMaxValueLength);
    auto* events = service->createCharacteristic(kEventsUuid, NIMBLE_PROPERTY::NOTIFY,
                                                  kMaxValueLength);
    auto* control = service->createCharacteristic(kControlUuid, NIMBLE_PROPERTY::INDICATE,
                                                   kMaxValueLength);
    static CommandCallbacks commandCallbacks(*events, *control);
    command->setCallbacks(&commandCallbacks);
    events->setCallbacks(&eventsCallbacks);
    control->setCallbacks(&controlCallbacks);

    auto* advertising = NimBLEDevice::getAdvertising();
    NimBLEAdvertisementData scanResponse;
    // The 128-bit UUID and full name do not fit together in legacy advertising.
    advertising->enableScanResponse(true);
    if (!advertising->addServiceUUID(kServiceUuid) ||
        !scanResponse.setName(deviceName) ||
        !advertising->setScanResponseData(scanResponse) ||
        !server->start() || !advertising->start()) {
        Serial.println("[BLE] Could not start GATT or advertising");
        return;
    }

    Serial.printf("[BLE] Advertising as %s\n", deviceName);
}

void loop() {
    delay(1);
}
