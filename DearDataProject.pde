ArrayList<Interaction> interactions = new ArrayList<Interaction>();
ArrayList<Day> days = new ArrayList<Day>();
String[] FEELINGS = {"Happy", "Excited", "Calm", "Stressed", "Anxious"};
int[] FEEL_COLORS = {0xFFF0A06E, 0xFFFAD264, 0xFF6EBEAA, 0xFFDC5A5A, 0xFF966EBE};
PGraphics waterBG;

void setup() {
  size(1300, 850);
  // Gradient water background, drawn once
  waterBG = createGraphics(width, height);
  waterBG.beginDraw();
  for (int y = 0; y < height; y++) {
    waterBG.stroke(lerpColor(color(20, 60, 85), color(10, 20, 40), y / (float) height));
    waterBG.line(0, y, width, y);
  }
  waterBG.endDraw();

  loadData();
  layoutPads();
  for (Day d : days) d.buildWaffle();
}

void draw() {
  image(waterBG, 0, 0);
  drawWaterEffects();

  // Title and subtitle
  fill(240, 240, 245); textSize(24); text("Interactions", 80, 55);
  fill(160, 170, 190); textSize(13); text("Interactions i have with others throughout a period of time", 80, 78);

  // Each day gets a small label and a faint line linking its pads
  for (Day d : days) {
    noStroke(); fill(160, 170, 190); textSize(10);
    text(d.name + " " + d.date, d.labelX - 8, d.labelY);
    noFill(); stroke(150, 200, 220, 40); strokeWeight(1.5);
    beginShape();
    for (Interaction p : d.pads) vertex(p.originalX, p.originalY);
    endShape();
  }

  // Move and draw every lily pad
  for (Interaction inter : interactions) { inter.updatePhysics(); inter.display(); }
  checkHover();
}

void drawWaterEffects() {
  float t = frameCount * 0.01;
  noFill();
  // Pass 0 = wide soft bands, pass 1 = thin bright lines on top
  for (int pass = 0; pass < 2; pass++) {
    stroke(pass == 0 ? color(120, 200, 220, 14) : color(190, 235, 245, 18));
    strokeWeight(pass == 0 ? 6 : 1.2);
    for (int i = 0; i < 14; i++) {
      beginShape();
      for (int x = 0; x <= width; x += 20)
        vertex(x, i * 65 + 20 + sin(x * 0.012 + t * 2 + i) * 14 + sin(x * 0.03 - t * 3 + i * 2) * 6);
      endShape();
    }
  }
  // Six slow ripples that grow and fade, then restart
  strokeWeight(1.5);
  for (int i = 0; i < 6; i++) {
    float phase = (frameCount * 0.4 + i * 90) % 180;
    stroke(180, 225, 240, map(phase, 0, 180, 40, 0));
    ellipse((i * 397 + 150) % (width - 200) + 100, (i * 211 + 100) % (height - 200) + 100, phase * 1.2, phase * 0.6);
  }
}

// One day: its interactions and a 24-hour waffle
class Day {
  String date, name;
  ArrayList<Interaction> pads = new ArrayList<Interaction>();
  int[] hours = new int[24];   // colour for each hour, 0 = no interaction
  int row;
  float labelX, labelY;

  Day(String date, String name) { this.date = date; this.name = name; }

  // Colour each hour by the feeling of the interaction in it (the longest one wins if several)
  void buildWaffle() {
    float[] longest = new float[24];
    for (Interaction p : pads) {
      if (p.hour >= 0 && p.hour < 24 && p.duration >= longest[p.hour]) {
        longest[p.hour] = p.duration;
        hours[p.hour] = getFeelingColor(p.feeling);
      }
    }
  }

  // The most common feeling across this day's interactions
  String mainFeeling() {
    int[] c = new int[FEELINGS.length];
    for (Interaction p : pads) { int i = feelingIndex(p.feeling); if (i >= 0) c[i]++; }
    int best = 0;
    for (int i = 1; i < c.length; i++) if (c[i] > c[best]) best = i;
    return FEELINGS[best];
  }
}

class Interaction {
  String day, dateStr, timeStr, type, impact, feeling, initiator, setting;
  float duration;
  int hour;      // hour of the day this interaction happened (0-23)
  Day dayRef;    // the day this interaction belongs to
  float x, y, originalX, originalY, vx, vy, angle = 0;
  final float PAD_SIZE = 26;

  Interaction(TableRow row) {
    day = row.getString("Day");
    dateStr = row.getString("Date");
    timeStr = row.getString("Time");
    type = row.getString("Interaction Type");
    duration = row.getFloat("Duration of Interaction");
    impact = row.getString("Impact on Day");
    feeling = row.getString("How i Felt");
    initiator = row.getString("Initiator");
    setting = row.getString("Setting");
    // "13:00" -> 13
    String[] hm = split(trim(timeStr), ':');
    hour = hm.length > 0 ? int(hm[0]) : -1;
  }

  // The mouse pushes the pad away and a spring pulls it home
  void updatePhysics() {
    if (mousePressed && dist(mouseX, mouseY, x, y) < 150) {
      float a = atan2(y - mouseY, x - mouseX);
      vx += cos(a) * 0.8;
      vy += sin(a) * 0.8;
    }
    vx = (vx + (originalX - x) * 0.05) * 0.85;
    vy = (vy + (originalY - y) * 0.05) * 0.85;
    x += vx;
    y += vy;
    if (abs(vx) > 0.05 || abs(vy) > 0.05) angle = atan2(vy, vx);
  }
