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
