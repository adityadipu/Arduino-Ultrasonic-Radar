import processing.serial.*;
import processing.sound.*;
import java.io.PrintWriter;

// === GLOBAL VARIABLES ===
Serial myPort;
PFont font;
SoundFile pingSound, alertSound;

float[] distanceMap = new float[181];
int currentAngle = 0;
float currentDistance = 0;

boolean isRecording = false;
PrintWriter logFile;

// Variables for new visual features
PVector[] noiseParticles = new PVector[200]; // For the noise floor
ArrayList<Float> distanceHistory = new ArrayList<>(); // For the oscilloscope

// === COLOR PALETTE ===
color bgColor = color(5, 15, 30);
color gridColor = color(50, 150, 255, 150);
color sweepColor = color(200, 255, 255);
color textColor = color(200, 255, 255);
color farColor = color(0, 255, 100);
color midColor = color(255, 255, 0);
color nearColor = color(255, 50, 50);

void setup() {
  size(800, 600);
  font = createFont("Consolas", 18, true);
  pingSound = new SoundFile(this, "ping.wav");
  alertSound = new SoundFile(this, "alert.wav");
  
  // Initialize the noise particles with random positions
  for (int i = 0; i < noiseParticles.length; i++) {
    float r = random(5, 350); // Random radius
    float a = random(PI, TWO_PI); // Random angle in the top half
    noiseParticles[i] = new PVector(r * cos(a), r * sin(a));
  }
  
  try {
    myPort = new Serial(this, Serial.list()[0], 9600);
    myPort.bufferUntil('\n');
  } catch (Exception e) {
    println("Error: Could not connect to Arduino.");
  }
}

void draw() {
  background(bgColor);
  
  // Set origin to the bottom-center for the radar arc
  translate(width / 2, height - 100); 
  
  drawNoiseFloor();
  drawRadarGrid();
  drawObjectMap();
  drawSweepingLine();
  
  // Reset coordinate system for UI elements
  resetMatrix();
  drawUiPanel();
  drawOscilloscope();
}

void mousePressed() {
  // Check if the click is within the Record button's area
  if (mouseX > width - 200 && mouseX < width - 40 && mouseY > height - 85 && mouseY < height - 65) {
    isRecording = !isRecording;
    if (isRecording) {
      String timestamp = nf(year(),4)+nf(month(),2)+nf(day(),2)+"_"+nf(hour(),2)+nf(minute(),2)+nf(second(),2);
      logFile = createWriter("radar_log_" + timestamp + ".csv");
      logFile.println("Timestamp,Angle,Distance");
    } else {
      logFile.flush();
      logFile.close();
    }
  }
}

void serialEvent(Serial myPort) {
  String inString = myPort.readStringUntil('\n');
  if (inString != null) {
    inString = trim(inString);
    String[] parts = split(inString, ',');
    if (parts.length == 2) {
      currentAngle = int(parts[0]);
      currentDistance = float(parts[1]);
      
      // Add current distance to our history for the oscilloscope
      distanceHistory.add(currentDistance);
      if (distanceHistory.size() > width - 40) {
        distanceHistory.remove(0);
      }
      
      if (currentDistance > 0) {
        distanceMap[currentAngle] = currentDistance;
        if (!alertSound.isPlaying()) { alertSound.play(); }
        if (isRecording) {
          logFile.println(millis() + "," + currentAngle + "," + currentDistance);
        }
      }
    }
  }
}

// === DRAWING FUNCTIONS ===

void drawRadarGrid() {
  stroke(gridColor);
  strokeWeight(2);
  noFill();
  
  // Draw the main arcs
  arc(0, 0, 700, 700, PI, TWO_PI);
  arc(0, 0, 500, 500, PI, TWO_PI);
  arc(0, 0, 300, 300, PI, TWO_PI);
  
  // Draw the radial lines and labels
  float angleStep = PI / 6;
  for (int i = 1; i < 6; i++) {
    line(0, 0, 350 * cos(PI + i * angleStep), 350 * sin(PI + i * angleStep));
  }
  
  textFont(font); fill(textColor); textAlign(CENTER, CENTER); textSize(16);
  text("30°", 370*cos(PI + angleStep*1), 370*sin(PI + angleStep*1));
  text("60°", 370*cos(PI + angleStep*2), 370*sin(PI + angleStep*2));
  text("90°", 0, -370);
  text("120°", 370*cos(PI + angleStep*4), 370*sin(PI + angleStep*4));
  text("150°", 370*cos(PI + angleStep*5), 370*sin(PI + angleStep*5));
}

void drawObjectMap() {
  for (int i = 0; i < distanceMap.length; i++) {
    float dist = distanceMap[i];
    if (dist > 0) {
      float mappedDist = dist * 8.75;
      float x = mappedDist * cos(radians(i - 180));
      float y = mappedDist * sin(radians(i - 180));
      
      if (dist < 15) { stroke(nearColor); } 
      else if (dist < 25) { stroke(midColor); } 
      else { stroke(farColor); }
      strokeWeight(5);
      point(x, y);
      
      distanceMap[i] *= 0.99; 
    }
  }
}

void drawSweepingLine() {
  float x = 350 * cos(radians(currentAngle - 180));
  float y = 350 * sin(radians(currentAngle - 180));
  noStroke();
  fill(sweepColor, 60);
  arc(0, 0, 700, 700, radians(currentAngle - 182), radians(currentAngle - 178), PIE);
  stroke(sweepColor);
  strokeWeight(2);
  line(0, 0, x, y);
  if (currentAngle % 20 == 0 && !pingSound.isPlaying()) {
    pingSound.play(1.0, 0.3);
  }
}

void drawUiPanel() {
  noStroke(); fill(0, 40); rect(0, height - 100, width, 100);
  stroke(gridColor); strokeWeight(2); line(0, height - 100, width, height - 100);

  // Live data display
  textFont(font); fill(textColor); textSize(20); textAlign(LEFT, CENTER);
  String distText = (currentDistance == 0) ? "---" : nf(currentDistance, 1, 1) + "cm";
  text("Angle: " + currentAngle + "°", 40, height - 65);
  text("Distance: " + distText, 40, height - 35);
  
  // Title and Record button
  textAlign(RIGHT, CENTER);
  textSize(24); text("ULTRASONIC SCANNER", width - 40, height - 35);
  if (isRecording) { fill(255, 0, 0); stroke(255, 100, 100); text("● REC", width - 120, height - 75); } 
  else { fill(textColor); stroke(gridColor); text("○ REC", width - 120, height - 75); }
  noFill(); strokeWeight(2); rect(width - 200, height - 85, 160, 20, 5);
}


void drawNoiseFloor() {
  strokeWeight(2);
  for (int i = 0; i < noiseParticles.length; i++) {
    stroke(0, 100, 0, random(20, 80));
    point(noiseParticles[i].x, noiseParticles[i].y);
    if (i == frameCount % noiseParticles.length) {
      float r = random(5, 350);
      float a = random(PI, TWO_PI);
      noiseParticles[i].set(r * cos(a), r * sin(a));
    }
  }
}

void drawOscilloscope() {
  int x = 20, y = 20, w = width - 40, h = 100;

  noStroke(); fill(0, 50); rect(x, y, w, h, 5);
  stroke(gridColor); strokeWeight(2); noFill(); rect(x, y, w, h, 5);

  noFill(); stroke(farColor); strokeWeight(2);
  beginShape();
  for (int i = 0; i < distanceHistory.size(); i++) {
    float val = distanceHistory.get(i);
    float plotX = map(i, 0, distanceHistory.size(), x, x + w);
    float plotY = map(val, 0, 40, y + h, y); // Map 0cm to bottom, 40cm to top
    vertex(plotX, plotY);
  }
  endShape();
  
  textFont(font); fill(textColor); textSize(12); textAlign(LEFT, CENTER);
  text("LIVE DISTANCE (cm)", x + 10, y + 15);
  // Corrected label positions
  text("40cm", x + 10, y + 30);
  text("0cm", x + 10, y + h - 15);
}
