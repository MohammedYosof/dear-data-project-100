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
  // Each day gets a small label and a faint line linking its pads
  for (Day d : days) {
    noStroke(); fill(160, 170, 190); textSize(10);
    text(d.name, d.labelX - 8, d.labelY);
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
  boolean[] real = new boolean[24];  // true = an interaction actually happened this hour
  int row;
  float labelX, labelY;

  Day(String date, String name) { this.date = date; this.name = name; }

  // Colour each hour by the feeling of the interaction in it (the longest one wins if several),
  // then carry each feeling forward into the empty hours after it
  void buildWaffle() {
    float[] longest = new float[24];
    for (Interaction p : pads) {
      if (p.hour >= 0 && p.hour < 24 && p.duration >= longest[p.hour]) {
        longest[p.hour] = p.duration;
        hours[p.hour] = getFeelingColor(p.feeling);
        real[p.hour] = true;
      }
    }
    int last = 0;
    for (int i = 0; i < 24; i++) {
      if (real[i]) last = hours[i];
      else if (last != 0) hours[i] = last;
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

  void display() {
    pushStyle(); pushMatrix();
    translate(x, y); rotate(angle);
    int col = getFeelingColor(feeling);
    float notch = radians(22), r = PAD_SIZE / 2;

    // Ring = setting: blue = home, orange = lecture/school, purple = other
    String s = setting.toLowerCase();
    noFill(); strokeWeight(1.5);
    stroke(s.contains("home") ? color(110, 180, 240, 180) :
           (s.contains("lecture") || s.contains("school")) ? color(240, 190, 110, 180) : color(180, 140, 220, 180));
    ellipse(0, 0, 34, 34);

    // Shadow, then the pad
    noStroke(); fill(0, 50);
    arc(1.5, 2, PAD_SIZE, PAD_SIZE, notch, TWO_PI - notch, PIE);
    fill(col, 230); stroke(darker(col, 0.6), 220); strokeWeight(1.2);
    arc(0, 0, PAD_SIZE, PAD_SIZE, notch, TWO_PI - notch, PIE);

    // Veins: longer interactions get more (3 to 8)
    int veins = constrain(int(map(duration, 1, 45, 3, 8)), 3, 8);
    stroke(darker(col, 0.55), 200); strokeWeight(1);
    for (int i = 0; i < veins; i++) {
      float a = notch + (TWO_PI - 2 * notch) * (i + 0.5) / veins;
      line(0, 0, cos(a) * r * 0.85, sin(a) * r * 0.85);
    }

    // Highlight, then centre dot = initiator: red = parent, green = classmate/friend, white = other
    noStroke(); fill(255, 45);
    ellipse(-r * 0.3, -r * 0.35, r * 0.7, r * 0.4);
    String who = initiator.toLowerCase();
    fill(who.contains("parent") ? color(255, 100, 100) :
         (who.contains("classmate") || who.contains("friend")) ? color(100, 255, 150) : color(255));
    ellipse(0, 0, 5, 5);
    popMatrix(); popStyle();
  }
}

int darker(int c, float k) { return color(red(c) * k, green(c) * k, blue(c) * k); }

int feelingIndex(String f) {
  if (f != null) for (int i = 0; i < FEELINGS.length; i++) if (f.trim().equalsIgnoreCase(FEELINGS[i])) return i;
  return -1;
}

int getFeelingColor(String f) {
  int i = feelingIndex(f);
  return i >= 0 ? FEEL_COLORS[i] : color(130, 150, 180);
}

// Shows details when the mouse is over a pad
void checkHover() {
  for (Interaction inter : interactions) {
    if (dist(mouseX, mouseY, inter.x, inter.y) >= 16) continue;
    noFill(); stroke(255); strokeWeight(2);
    ellipse(inter.x, inter.y, 38, 38);
    // Info card along the bottom
    fill(25, 30, 45, 245); stroke(80, 100, 130); strokeWeight(1.5);
    rect(75, height - 210, width - 150, 135, 10);
    fill(240, 245, 255); textSize(12);
    text("Day: " + inter.day + " (" + inter.dateStr + " " + inter.timeStr + ") | Type: " + inter.type +
         " | Duration: " + int(inter.duration) + "m", 95, height - 175);
    text("Initiator: " + inter.initiator + " | Setting: " + inter.setting + " | Feeling: " + inter.feeling +
         " | Impact: " + inter.impact, 95, height - 150);
    drawWaffleCard(inter);
  }
}

// The day's 24 hours as a 6 x 4 grid, with this pad's hour outlined in white
void drawWaffleCard(Interaction inter) {
  Day d = inter.dayRef;
  float w = 200, h = 128;
  float px = constrain(inter.x - w / 2, 10, width - w - 10);
  float py = inter.y + 26;
  if (py + h > height - 10) py = inter.y - 26 - h;

  pushStyle();
  fill(25, 30, 45, 245); stroke(80, 100, 130); strokeWeight(1.5);
  rect(px, py, w, h, 8);
  noStroke(); fill(200, 210, 230); textSize(11);
  text(d.name + " " + d.date + ", 24 hours", px + 10, py + 16);

  // Each row is 6 hours; the number on the left is the row's starting hour
  textSize(8);
  for (int i = 0; i < 24; i++) {
    float sx = px + 28 + (i % 6) * 16, sy = py + 26 + (i / 6) * 16;
    if (i % 6 == 0) { noStroke(); fill(140, 150, 170); text(nf(i, 2), px + 10, sy + 10); }
    if (d.hours[i] == 0) fill(45, 55, 75);
    else if (d.real[i]) fill(d.hours[i]);
    else fill(d.hours[i], 110);  // faded = mood carried over from earlier
    if (i == inter.hour) { stroke(255); strokeWeight(2); } else { stroke(40, 50, 70); strokeWeight(0.5); }
    rect(sx, sy, 14, 14, 2);
  }

  // Legend, plus grey for hours with no interaction
  noStroke(); textSize(9);
  for (int i = 0; i <= FEELINGS.length; i++) {
    boolean none = i == FEELINGS.length;
    fill(none ? color(45, 55, 75) : FEEL_COLORS[i]);
    rect(px + 132, py + 28 + i * 14, 7, 7, 1);
    fill(200, 210, 230);
    text(none ? "None" : FEELINGS[i], px + 144, py + 35 + i * 14);
  }

  fill(240, 245, 255); textSize(10);
  text(d.pads.size() + " interactions, mostly " + d.mainFeeling(), px + 10, py + h - 10);
  popStyle();
}

void loadData() {
  Table table = loadTable("interactions.txt", "header, csv");
  if (table == null) { println("ERROR: Could not find interactions.txt inside the data folder!"); return; }
  println("SUCCESS! Loaded " + table.getRowCount() + " interactions from spreadsheet.");
  for (TableRow row : table.rows()) {
    Interaction p = new Interaction(row);
    // Find this interaction's day, or start a new one
    Day d = null;
    for (Day other : days) if (other.date.equals(p.dateStr)) d = other;
    if (d == null) { d = new Day(p.dateStr, p.day); days.add(d); }
    d.pads.add(p);
    p.dayRef = d;
    interactions.add(p);
  }
}

// Places pads left to right with a gap between days, never splitting a day across two rows
void layoutPads() {
  float spacing = 50, gap = 40, left = 110, right = width - 100, cx = left;
  int row = 0;
  for (Day d : days) {
    if (cx > left && cx + (d.pads.size() - 1) * spacing > right) { cx = left; row++; }
    d.row = row;
    d.labelX = cx;
    for (Interaction p : d.pads) { p.originalX = p.x = cx; cx += spacing; }
    cx += gap;
  }
  // Spread the rows to fit between the title and the info card
  float rowH = constrain(460.0 / max(row, 1), 70, 125);
  int i = 0;
  for (Day d : days) {
    d.labelY = 165 + d.row * rowH - 26;
    for (Interaction p : d.pads) p.originalY = p.y = 165 + d.row * rowH + sin(i++ * 0.5 + d.row) * 10;
  }
}
