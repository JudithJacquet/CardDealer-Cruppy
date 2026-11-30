#include "DiagnosticPins.h"
#include "Diagnostics.h"

namespace diagnostics {

void initializeActuators() {
    pinMode(pins::kStepperEnable, INPUT_PULLUP);

    digitalWrite(pins::kStepperStep, LOW);
    pinMode(pins::kStepperStep, OUTPUT);
    pinMode(pins::kStepperDirection, INPUT);

    for (const uint8_t input : pins::kDcDriverInputs) {
        digitalWrite(input, LOW);
        pinMode(input, OUTPUT);
    }
}

}  // namespace diagnostics
