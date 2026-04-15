#include <HX711.h>
#include <Servo.h>

// --- PIN DEFINITIONS ---
const int LOADCELL_DOUT_PIN = 14; // D5
const int LOADCELL_SCK_PIN = 12;  // D6
const int MOTOR_IN1 = 5;          // D1
const int MOTOR_IN2 = 4;          // D2
const int MOTOR_ENA = 15;         // D8
const int SERVO_PIN = 13;         // D7

HX711 scale;
Servo bottomServo;

// --- STATE ---
bool isFeeding = false;
float targetWeight = 0;
float currentWeight = 0;
float calibration_factor = 405.0; 
unsigned long lastStatusUpdate = 0;

void setup() {
  Serial.begin(115200);
  Serial.setTimeout(10);
  
  pinMode(MOTOR_IN1, OUTPUT);
  pinMode(MOTOR_IN2, OUTPUT);
  pinMode(MOTOR_ENA, OUTPUT);
  stopMotor();

  // Initialize Servo
  bottomServo.attach(SERVO_PIN);
  closePanel(); // Ensure it starts closed

  scale.begin(LOADCELL_DOUT_PIN, LOADCELL_SCK_PIN);
  scale.set_scale(calibration_factor);
  
  // Tare the scale on startup so it starts at 0.0
  Serial.println("MSG:TARING_SCALE...");
  if (scale.wait_ready_timeout(2000)) {
    scale.tare();
    Serial.println("MSG:SYSTEM_READY");
  } else {
    Serial.println("MSG:ERROR_SCALE_TIMEOUT");
  }
}

void loop() {
  // 1. NON-BLOCKING SERIAL COMMANDS
  if (Serial.available() > 0) {
    String cmd = Serial.readStringUntil('\n');
    cmd.trim();

    if (cmd.startsWith("START:")) {
      targetWeight = cmd.substring(6).toFloat();
      if (targetWeight > 0) {
        isFeeding = true;
        closePanel(); // Ensure closed when starting
        Serial.println("MSG:MOTOR_ON");
      }
    } else if (cmd.startsWith("SET_SCALE:")) {
      calibration_factor = cmd.substring(10).toFloat();
      scale.set_scale(calibration_factor);
      Serial.print("MSG:SCALE_UPDATED:");
      Serial.println(calibration_factor);
    } else if (cmd == "STOP") {
      isFeeding = false;
      stopMotor();
      Serial.println("MSG:MOTOR_OFF");
    } else if (cmd == "TARE") {
      scale.tare();
      Serial.println("MSG:TARED");
    } else if (cmd == "OPEN") {
      openPanel();
    } else if (cmd == "CLOSE") {
      closePanel();
    }
  }

  // 2. SCALE READING
  static unsigned long lastScaleRead = 0;
  if (millis() - lastScaleRead > 150) {
    if (scale.is_ready()) {
      float reading = scale.get_units(1);
      // Clamp negative values and minor noise to 0 directly
      if (reading < 3.0) {
        currentWeight = 0;
      } else {
        currentWeight = reading;
      }
    }
    lastScaleRead = millis();
  }

  // 3. MOTOR & SERVO LOGIC
  if (isFeeding) {
    if (currentWeight >= targetWeight && targetWeight > 0) {
      isFeeding = false;
      stopMotor();
      Serial.println("MSG:TARGET_REACHED");
      
      // AUTO DISPENSE CYCLE
      Serial.println("MSG:OPENING_PANEL");
      openPanel();
      
      // Wait for food to fall (non-blocking status updates during delay)
      unsigned long waitStart = millis();
      while(millis() - waitStart < 5000) { // Adjusted to 5 seconds
        // Continue sending data so app doesn't think we're disconnected
        if (millis() - lastStatusUpdate > 500) {
          sendData();
          lastStatusUpdate = millis();
        }
        yield(); 
      }
      
      Serial.println("MSG:CLOSING_PANEL");
      closePanel();
    } else {
      runMotor(); 
    }
  } else {
    stopMotor();
  }

  // 4. PERIODIC STATUS Update
  if (millis() - lastStatusUpdate > 300) {
    sendData();
    lastStatusUpdate = millis();
  }
}

void sendData() {
  // We use the currentWeight updated consistently in loop()
  Serial.print("DATA:weight=");
  Serial.print(currentWeight, 1);
  Serial.print(",feeding=");
  Serial.println(isFeeding ? "1" : "0");
}

void runMotor() {
  digitalWrite(MOTOR_IN1, HIGH);
  digitalWrite(MOTOR_IN2, LOW);
  analogWrite(MOTOR_ENA, 500); // 500 (out of 1023) for a slow steady spin
}

void stopMotor() {
  digitalWrite(MOTOR_IN1, LOW);
  digitalWrite(MOTOR_IN2, LOW);
  analogWrite(MOTOR_ENA, 0);
}

void openPanel() {
  bottomServo.write(0); // Swapped and maximized for wide open
}

void closePanel() {
  bottomServo.write(180); // Maxed out to 180 for a full tight close
}

