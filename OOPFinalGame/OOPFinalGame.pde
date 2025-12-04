// The game uses three basic states.
// PLAY = normal gameplay
// WIN = player reached the goal
// LOSE = player failed or fell off
int STATE_PLAY = 0;
int STATE_WIN = 1;
int STATE_LOSE = 2;

int gameState = STATE_PLAY;

// One player object
Player player;

// A list that stores all platforms in the game
ArrayList<Platform> platforms;


void setup() {
  size(400, 600);
  textAlign(CENTER, CENTER);
  rectMode(CENTER);

  initGame();   // set up everything for a new run
}

// This function resets the player and platforms.
// I call this at the start, and also when restarting after win or lose.
void initGame() {
  gameState = STATE_PLAY;

  // create the player near the bottom
  player = new Player(width/2, height - 120);

  // start with an empty list of platforms
  platforms = new ArrayList<Platform>();

  // first platform under the player
  platforms.add(new Platform(width/2, height - 80));

  // create several platforms above it
  // here I use random() so the layout feels more natural
  float startY = height - 160;  // first platform above the player
  float gapY = 80;              // distance between platforms

  for (int i = 0; i < 5; i++) {

    // move each platform higher
    float y = startY - i * gapY;

    // random horizontal position
    float x = random(60, width - 60);  
    // (I keep a small margin so platforms don't spawn on the very edge)

    platforms.add(new Platform(x, y));
  }
}



void draw() {

  background(220);

  if (gameState == STATE_PLAY) {
    updateGame();
    displayGame();
  } 
  else if (gameState == STATE_WIN) {
    showWinScreen();
  } 
  else if (gameState == STATE_LOSE) {
    showLoseScreen();
  }
}


// Basic update logic for the PLAY state.
void updateGame() {
  player.update();

  for (Platform p : platforms) {
    p.update();
  }

}


// Draw everything during PLAY
void displayGame() {
  for (Platform p : platforms) {
    p.display();
  }
  player.display();
}


// Simple WIN screen
void showWinScreen() {
  background(0, 150, 0);
  fill(255);
  textSize(36);
  text("WIN!", width/2, height/2);

  textSize(18);
  text("Press SPACE to restart", width/2, height/2 + 40);
}


// Simple LOSE screen
void showLoseScreen() {
  background(50);
  fill(255);
  textSize(36);
  text("You Lose", width/2, height/2);

  textSize(18);
  text("Press SPACE to restart", width/2, height/2 + 40);
}


// Handle input
void keyPressed() {

  if (gameState == STATE_PLAY) {

    // move player left and right
    if (keyCode == LEFT) {
      player.moveLeft();
    }
    else if (keyCode == RIGHT) {
      player.moveRight();
    }

    // temporary jump (real jump comes later)
    if (key == ' ' || keyCode == UP) {
      player.jump();
    }
  }

  // restart after win or lose
  else if (gameState == STATE_WIN || gameState == STATE_LOSE) {
    if (key == ' ') {
      initGame();
    }
  }
}


// Player class
class Player {

  // only store position for now
  PVector pos;
  PVector vel;
  // velocity controls how the player moves every frame
  // vel.y changes because of gravity and jumping
  float size = 40;
  float gravity = 0.5;  // gravity pulls the player downward each frame
  float jumpPower = -10; // a negative value means moving upward in Processing

  Player(float x, float y) {
    pos = new PVector(x, y);
    vel = new PVector(0, 0);
  }

  void update() {
    // apply gravity each frame
    vel.y += gravity;
    // move player vertically using velocity
    pos.y += vel.y;
    // prevent going off-screen (bottom)
    if (pos.y > height + size) {
      // if player falls too far = lose
      gameState = STATE_LOSE;
    }

    // keep the player inside the screen horizontally
    pos.x = constrain(pos.x, size/2, width - size/2);
  }

  void moveLeft() {
    pos.x -= 5;
  }

  void moveRight() {
    pos.x += 5;
  }

  void jump() {
    vel.y = jumpPower;  
    // give the player an instant upward push
  }

  void display() {
    fill(0);
    rect(pos.x, pos.y, size, size);
  }
}


// Platform class
class Platform {

  float x, y;
  float w, h;

  Platform(float x, float y) {
    this.x = x;
    this.y = y;
    w = 90;
    h = 16;
  }

  void update() {
    // platforms do not move yet
  }

  void display() {
    fill(255, 150, 0);
    rect(x, y, w, h, 4);
  }
}
