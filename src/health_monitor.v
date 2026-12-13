
#define TEMP_PIN A0
#define VOLT_PIN A1

#define HEARTBEAT_BUTTON D2
#define COMM_BUTTON D3

#define RED_LED D4
#define BUZZER D5
#define GREEN_LED D13

#define TEMP_LIMIT 70.0
#define VOLT_LIMIT 4.5

float temperature;
float voltage;

unsigned long previousTime = 0;

void setup()
{
  Serial.begin(115200);
  analogReadResolution(12);

  pinMode(HEARTBEAT_BUTTON, INPUT_PULLUP);
  pinMode(COMM_BUTTON, INPUT_PULLUP);

  pinMode(RED_LED, OUTPUT);
  pinMode(GREEN_LED, OUTPUT);
  pinMode(BUZZER, OUTPUT);

  Serial.println("SYSTEM HEALTH MONITOR");
  Serial.println("STM32 C031C6");
}

void loop()
{
  int tempADC = analogRead(TEMP_PIN);
  int voltADC = analogRead(VOLT_PIN);

  temperature = (tempADC / 4095.0) * 100.0;
  voltage = (voltADC / 4095.0) * 5.0;

  bool tempFault = temperature > TEMP_LIMIT;
  bool voltageFault = voltage < VOLT_LIMIT;

  bool heartbeatFault =
    digitalRead(HEARTBEAT_BUTTON) == LOW;

  bool communicationFault =
    digitalRead(COMM_BUTTON) == LOW;

  bool fault = tempFault || voltageFault ||
               heartbeatFault || communicationFault;

  digitalWrite(GREEN_LED, !fault);
  digitalWrite(RED_LED, fault);
  digitalWrite(BUZZER, fault);

  if (millis() - previousTime >= 1000)
  {
    previousTime = millis();

    Serial.println("\n--- HEALTH REPORT ---");

    Serial.print("Temperature: ");
    Serial.println(temperature);

    Serial.print("Voltage: ");
    Serial.println(voltage);

    if (!fault)
      Serial.println("SYSTEM HEALTHY");

    if (tempFault)
      Serial.println("F001: HIGH TEMPERATURE");

    if (voltageFault)
      Serial.println("F002: LOW VOLTAGE");

    if (heartbeatFault)
      Serial.println("F003: HEARTBEAT FAILURE");

    if (communicationFault)
      Serial.println("F004: COMMUNICATION FAILURE");
  }
}
