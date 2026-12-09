Dear DATA Project – READ ME
What is my data about?
My data is about the social interactions I had during my day and how each one made me feel. Every time I had an interaction (for example a conversation with a parent, a classmate or a friend), I recorded when it happened, what type it was, how long it lasted, where I was, who started it, how it affected the rest of my day and how I felt about it.
I wanted to see whether patterns appear in my days, such as which settings or people leave me feeling calm and which leave me stressed, and how one interaction can colour the hours that follow it. The data is stored in 'interactions.txt' inside the sketch's data folder.
/--------------------------
What data did I collect?
I collected the day of the week and the date an interaction took place, the time of day it took place (my sketch uses hours), The kind of interaction it was, how long the interaction lasted in mins, How the interaction affected the rest of my day, 5 different feelings(happy, excited, calm, stressed, or anxious), who started the Interaction (e.g. parent, classmate, friend), where the interaction took place (e.g. home, lecture/school, other).
/--------------------------
How to read the data from a visual perspective?
Run the Processing sketch (it is a single tab with two classes, Day and Interaction). Make sure 'interactions.txt' is inside the sketch's data folder, otherwise the console will show an error and nothing will be drawn.
You will see a dark blue underwater scene with slowly drifting wave lines and ripples that grow and fade. This moving water is purely atmosphere and represents the passing of time. Floating on the water are lily pads, one for each recorded interaction. The pads are placed left to right and grouped by day. Each day has a small label (the day name) and a faint line linking its pads together. When there are too many days to fit on one row, the layout moves on to a new row without splitting a day in half.
Each lily pad encodes four pieces of data at once:
- Pad colour = how I felt. Each feeling has its own colour (see the key below).
- Outer ring = setting. Blue means home, orange means lecture or school, and purple means anywhere else.
- Centre dot = initiator. Red means a parent started it, green means a classmate or friend, and white means someone else.
- Number of veins = duration. Longer interactions have more veins on the pad, from 3 (short) up to 8 (45 minutes or more).
Feeling colour Key:
- Happy = Peach/orange
- Excited = Yellow
- Calm = Teal/green
- Stressed = Red
- Anxious = Purple
The 24-hour waffle chart:
When you hover over a pad, two things appear:
- An information card along the bottom showing the day, date, time, interaction type, duration, initiator, setting, feeling and impact for that interaction.
- A waffle chart next to the pad showing the whole day as a 6 × 4 grid of 24 squares, one per hour. Each row covers six hours and the number on the left is the first hour of that row. A square is coloured by the feeling of the interaction in that hour (if there were several in the same hour, the longest one wins).
Reading the waffle squares:
- A solid square means an interaction really happened in that hour.
- A faded square means no interaction was recorded, so the last feeling is carried forward from earlier in the day, showing how a mood can linger.
- A dark grey square means no interaction has happened yet that day.
- The hour of the pad you are hovering over is outlined in white.
- A small legend sits beside the grid, and under it is a summary such as '5 interactions, mostly Calm', which is the most common feeling of that day.
How to interact with the program:
- Move the mouse over any lily pad to see its details and the waffle chart for its day.
- Press and hold the mouse button near the pads to push them away across the water. When you let go, a spring pulls each pad back to its home position and the pads turn to face the direction they are moving.
No - clicking on menus is needed, so everything can be explored using only the mouse.
/--------------------
Design Process (SCAMPER):
- Substitute: Instead of a plain chart or table of interactions, each data point became a lily pad, so feelings, settings and people could be shown on the same object instead of in separate graphs.
- Combine: I combined a nature theme (a pond with lily pads) with data encoding. Colour, ring, centre dot and veins each carry a different field, and the waffle chart adds the time-of-day view when you hover.
- Adapt: The waffle chart adapts the idea of a daily timeline into a compact grid of 24 hours, and the faded squares carry a feeling forward to show how moods continue after an interaction.
- Modify: I made the scene feel alive by adding layered moving waves, ripples that grow and fade, and pads that react to the mouse with physics (push away, spring back) instead of staying still.
- Put to another use: I used sin() to build the moving water lines, and the pad physics (velocity, spring and damping) to make the pads behave like they are floating.
- Eliminate: I removed extra text from the main screen so that details only appear on hover, keeping the pond clean. Only one info card and one waffle chart show at a time.
- Reverse / Rearrange: Days are grouped together instead of listing interactions in a single long line, and rows are spaced out automatically to fit the screen.
What I could have done to improve the code?:
- Split the sketch into separate tabs (for example Day, Interaction and a Layout or Display file) instead of keeping everything in one tab, so it is easier to read and maintain.
- Separate the logic (loading data, building the waffle, physics) from the drawing code (pads, info card, waffle card, water effects), for example by moving the display code out of the Interaction class.
- Replace the fixed numbers used for sizes and positions with named constants, and make the layout adjust if the screen size changes.
- Let the user filter by feeling, setting or initiator so patterns are easier to compare.

What did I use to help me?:
- [AI tools such as Claude or GPT for debugging and suggestions. And used them and any problems i ran into.]
- [Processing.org reference, for example for beginShape(), endShape(), createGraphics(), loadTable() and lerpColor().]
- [Web searches and course resources such as Moodle, for example for choosing the feeling colours.]






