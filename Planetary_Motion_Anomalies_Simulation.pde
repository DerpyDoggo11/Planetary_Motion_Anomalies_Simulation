import controlP5.*;

ControlP5 cp5;

float a = 200;       // semi-major axis
float e = 0.0167;    // eccentricity (slider-controlled)
float b;             // semi-minor axis
float timeStep = 0.5; // time increment (slider-controlled)
float meanAngle = 0;

PVector earthPos;
PVector sunPos;
PVector ellipseCenter;

void setup() {
  size(800, 600);
  cp5 = new ControlP5(this);

  cp5.addSlider("eccentricity")
    .setPosition(20, 20)
    .setSize(200, 20)
    .setRange(0.0, 0.5)
    .setValue(e)
    .setCaptionLabel("Eccentricity");

  cp5.addSlider("timeStep")
    .setPosition(20, 50)
    .setSize(200, 20)
    .setRange(0.1, 5)
    .setValue(timeStep)
    .setCaptionLabel("Time Step");

  ellipseCenter = new PVector(width / 2, height / 2);
  sunPos = new PVector(ellipseCenter.x + a * e, ellipseCenter.y);
}

void draw() {
  background(0);
  fill(255);
  textSize(14);
  text("Mean Anomaly (gray)\nEccentric Anomaly (red)\nTrue Anomaly (green)", 20, 90);

  e = cp5.getController("eccentricity").getValue();
  timeStep = cp5.getController("timeStep").getValue();
  b = a * sqrt(1 - e * e);
  sunPos.set(ellipseCenter.x + a * e, ellipseCenter.y);

  // Advance time
  meanAngle += TWO_PI / 365.25 * timeStep;

  // Solve Kepler's Equation: M = E - e*sin(E)
  float M = meanAngle % TWO_PI;
  float E = M;
  for (int i = 0; i < 5; i++) {
    E = M + e * sin(E);
  }

  // Convert to true anomaly
  float theta = 2 * atan2(sqrt(1 + e) * sin(E / 2), sqrt(1 - e) * cos(E / 2));

  // Compute radial distance
  float r = a * (1 - e * cos(E));

  // Compute Earth position
  earthPos = new PVector(r * cos(theta), r * sin(theta), 0);
  earthPos.add(sunPos);

  // Draw ellipse
  noFill();
  stroke(100);
  beginShape();
  for (float t = 0; t < TWO_PI; t += 0.01) {
    float x = a * cos(t);
    float y = b * sin(t);
    vertex(x + ellipseCenter.x, y + ellipseCenter.y);
  }
  endShape();
   
  noFill();
  stroke(100);
  circle(400, 300, 400);

  // Draw Sun
  fill(255, 204, 0);
  noStroke();
  ellipse(sunPos.x, sunPos.y, 20, 20);

  // Draw Earth
  fill(0, 100, 255);
  ellipse(earthPos.x, earthPos.y, 10, 10);

  // Draw mean anomaly line (gray)
  stroke(150);
  PVector meanVec = new PVector(a * cos(M), b * sin(M));
  meanVec.add(ellipseCenter);
  line(ellipseCenter.x, ellipseCenter.y, meanVec.x, meanVec.y);

  // Draw eccentric anomaly line (red)
  stroke(255, 0, 0);
  PVector eccVec = new PVector(a * cos(E), b * sin(E));
  eccVec.add(ellipseCenter);
  line(ellipseCenter.x, ellipseCenter.y, eccVec.x, eccVec.y);

  // Draw true anomaly line (green)
  stroke(0, 255, 0);
  line(sunPos.x, sunPos.y, earthPos.x, earthPos.y);
}
