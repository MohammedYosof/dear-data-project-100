ArrayList<Interaction> interactions = new ArrayList<Interaction>();

String[] FEELINGS = {"Happy", "Excited", "Calm", "Stressed", "Anxious"};
int[] FEEL_COLORS = {0xFFF0A06E, 0xFFFAD264, 0xFF6EBEAA, 0xFFDC5A5A, 0xFF966EBE};  // same RGB values as before
int[] feelingCounts = new int[5];   // interactions per feeling across the whole week

PGraphics waterBG;   // pre-rendered water gradient

void setup() {
  size(1300, 850);
  smooth();
  
  // Build the water gradient once (light teal at the top -> deep navy at the bottom)
  waterBG = createGraphics(width, height);
  waterBG.beginDraw();
  for (int y = 0; y < height; y++) {
    float t = y / (float) height;
    int c = lerpColor(color(20, 60, 85), color(10, 20, 40), t);
    waterBG.stroke(c);
    waterBG.line(0, y, width, y);
  }
  waterBG.endDraw();
  
  loadData();
  for (Interaction inter : interactions) {
    int idx = feelingIndex(inter.feeling);
    if (idx >= 0) feelingCounts[idx]++;
  }
  for (Interaction inter : interactions) inter.buildWaffle();
}

void draw() {
  image(waterBG, 0, 0);
  drawWaterEffects();
  
  // Ripple at the cursor while dragging (matches the push effect on the pads)
  if (mousePressed) {
    noFill();
    stroke(200, 235, 245, 90);
    strokeWeight(1.5);
    float r = (frameCount * 3) % 60;
    ellipse(mouseX, mouseY, r * 2, r * 1.2);
    ellipse(mouseX, mouseY, r * 1.2, r * 0.7);
  }
  
  fill(240, 240, 245);
  textSize(24);
  text("Interactions", 80, 55);
  textSize(13);
  fill(160, 170, 190);
  text("Interactions i have with others throughout a period of time", 80, 78);
  
  // Faint wavy guide lines behind each row of lily pads (20 per row) - now like gentle surface currents
  noFill();
  stroke(150, 200, 220, 40);
  strokeWeight(1.5);
  for (int r = 0; r < ceil(interactions.size() / 20.0); r++) {
    beginShape();
    for (int i = r * 20; i < min((r + 1) * 20, interactions.size()); i++) {
      vertex(interactions.get(i).originalX, interactions.get(i).originalY);
    }
    endShape();
  }
  
  for (Interaction inter : interactions) {
    inter.updatePhysics();
    inter.display();
  }
  checkHover();
}

// ===== WATER EFFECTS: animated background details =====
void drawWaterEffects() {
  // Time value that slowly increases, so the waves move
  float t = frameCount * 0.01;
  
  // Wide, soft bands of light (two sine waves added together make each wave)
  noFill();
  for (int i = 0; i < 14; i++) {
    float baseY = i * 65 + 20;
    stroke(120, 200, 220, 14);
    strokeWeight(6);
    beginShape();
    for (int x = 0; x <= width; x += 20) {
      float y = baseY + sin(x * 0.012 + t * 2 + i) * 14
                      + sin(x * 0.03 - t * 3 + i * 2) * 6;
      vertex(x, y);
    }
    endShape();
  }
  
  // Thin bright lines drawn on top of the wide bands
  for (int i = 0; i < 14; i++) {
    float baseY = i * 65 + 20;
    stroke(190, 235, 245, 18);
    strokeWeight(1.2);
    beginShape();
    for (int x = 0; x <= width; x += 20) {
      float y = baseY + sin(x * 0.012 + t * 2 + i) * 14
                      + sin(x * 0.03 - t * 3 + i * 2) * 6;
      vertex(x, y);
    }
    endShape();
  }
