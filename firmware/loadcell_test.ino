#include <HX711.h>

// --- PIN DEFINITIONS ---
const int LOADCELL_DOUT_PIN = 14; // D5
const int LOADCELL_SCK_PIN = 12;  // D6

HX711 scale;

void setup() {
  Serial.begin(115200);
  delay(1000);
  
  Serial.println("\n========================================");
  Serial.println("   HX711 LOAD CELL DIAGNOSTIC TEST");
  Serial.println("========================================");
  
  scale.begin(LOADCELL_DOUT_PIN, LOADCELL_SCK_PIN);
  
  Serial.println("Checking sensor connection...");
  delay(1000);
}

void loop() {
  if (scale.is_ready()) {
    long reading = scale.read();
    float units = scale.get_units(1);
    
    Serial.print("Raw Value: ");
    Serial.print(reading);
    Serial.print(" | Units: ");
    Serial.println(units);
  } else {
    Serial.println("ERROR: HX711 not found. Check your wires (DT/SCK/VCC/GND)");
  }
  
  delay(250); // Scan 4 times per second
}
