#include <Servo.h>

// Define the pins for the ultrasonic sensor and servo
const int trigPin = 10;
const int echoPin = 11;
const int servoPin = 9;

Servo myServo; // Create a servo object

void setup() {
  Serial.begin(9600);
  myServo.attach(servoPin);
  pinMode(trigPin, OUTPUT);
  pinMode(echoPin, INPUT);
}

void loop() {
  // Sweep the servo from 15 degrees to 165 degrees
  for (int angle = 15; angle <= 165; angle++) {
    myServo.write(angle);
    delay(20);
    long distance = getDistance();
    Serial.print(angle);
    Serial.print(",");
    Serial.println(distance);
  }

  // Sweep the servo back from 165 degrees to 15 degrees
  for (int angle = 165; angle > 15; angle--) {
    myServo.write(angle);
    delay(20);
    long distance = getDistance();
    Serial.print(angle);
    Serial.print(",");
    Serial.println(distance);
  }
}

// Function to measure distance, ignoring anything beyond 40cm
long getDistance() {
  digitalWrite(trigPin, LOW);
  delayMicroseconds(2);
  digitalWrite(trigPin, HIGH);
  delayMicroseconds(10);
  digitalWrite(trigPin, LOW);

  long duration = pulseIn(echoPin, HIGH, 25000); // 25ms timeout
  long distance = duration * 0.0343 / 2;

  if (distance > 40 || distance <= 2) {
    return 0; // Return 0 for invalid readings
  }
  return distance;
}