# Interactive Ultrasonic Radar System 📡

![Radar in Action](radar_in_action.gif)

This is an interactive radar system built from scratch using an Arduino microcontroller and a custom visualization application made with Processing. It detects objects in real-time, maps them on a professional interface, and provides audible and visual feedback.

---

### ## Key Features ✨
* **Real-time Object Mapping:** Detects objects using an HC-SR04 ultrasonic sensor and maps them on a 180° display.
* **Professional UI:** Features a clean, dark-themed user interface with a shimmering "noise floor," a live oscilloscope, and a data panel.
* **Color-Coded Detections:** Detected objects are color-coded based on proximity:
    * 🔴 **Red:** Danger ( < 15cm )
    * 🟡 **Yellow:** Caution ( < 25cm )
    * 🟢 **Green:** Safe ( > 25cm )
* **Audible Alerts:** Includes a classic "ping" sound for the sweep and a distinct "alert" sound for new detections.
* **Session Recording:** Allows users to record all detection data (timestamp, angle, distance) to a `.csv` file for later analysis.

---

### ## Hardware & Software
#### Hardware
* Arduino Uno (or compatible board)
* HC-SR04 Ultrasonic Sensor
* SG90 Micro Servo Motor
* Breadboard and Jumper Wires

#### Software
* Arduino IDE
* Processing 4

---

### ## Setup & Installation
1.  **Hardware:** Assemble the circuit according to the diagram below.
2.  **Arduino:** Open the `Arduino_Sketch/Arduino_Sketch.ino` file in the Arduino IDE. Select your board and port, and upload the sketch.
3.  **Processing:** Open the `Processing_Sketch/Processing_Sketch.pde` file in Processing. Make sure the `data` folder with the sound files (`ping.wav`, `alert.wav`) is inside the sketch folder.
4.  **Run:** Run the Processing sketch. The radar display should appear and start sweeping.

---

### ## Circuit Diagram 🔌


![Circuit Diagram](circuit_diagram.png)
