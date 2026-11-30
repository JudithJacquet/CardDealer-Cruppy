#pragma once

#include <Arduino.h>

namespace diagnostics {
namespace pins {

constexpr uint8_t kHopperLeft = 36;
constexpr uint8_t kHopperRight = 39;
constexpr uint8_t kReservoir = 34;
constexpr uint8_t kBatterySense = 35;
constexpr uint8_t kCardLeft = 19;
constexpr uint8_t kCardRight = 18;
constexpr uint8_t kLimitSwitch = 23;
constexpr uint8_t kI2cSda = 21;
constexpr uint8_t kI2cScl = 22;

constexpr uint8_t kStepperEnable = 14;
constexpr uint8_t kStepperStep = 4;
constexpr uint8_t kStepperDirection = 2;
constexpr uint8_t kStepperUartRx = 16;
constexpr uint8_t kStepperUartTx = 17;

constexpr uint8_t kDcDriverInputs[] = {32, 33, 25, 26, 27, 13};
constexpr uint8_t kBuzzer = 15;

}  // namespace pins
}  // namespace diagnostics
