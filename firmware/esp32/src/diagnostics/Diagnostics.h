#pragma once

namespace diagnostics {

void initializeActuators();
void initializeInputs();
void printInputs();
void startI2cScan();
void updateI2cScan();
void printAs5600();
void printTmc2209();
void initializeBuzzer();
void handleBuzzerCommand(const char* command);
void updateBuzzer();

}  // namespace diagnostics
