import processing.sound.*;

SoundFile jumpSound;
SoundFile winSound;
SoundFile loseSound;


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

// images for different player characters
PImage[] playerSprites;

PImage bgGame;
PImage bgWin;
PImage bgLose;

int currentSpriteIndex = 0;

// each sprite's vertical offset, so feet sit on the platform
float[] spriteYOffset = { 0, 9, 10 };  
// index 0 = green, 1 = yellow, 2 = blue


// A list that stores all platforms in the game
ArrayList<Platform> platforms;

// keys for continuous movement
boolean leftHeld = false;
boolean rightHeld = false;

// world scrolling and win progress
float worldSpeed = 1.0;      // base falling speed for platforms
float progress = 0;          // how far the player has climbed
float WIN_DISTANCE = 3000;   // distance needed to win (you can tweak this)



void setup() {
  size(400, 600);
  textAlign(CENTER, CENTER);
  rectMode(CENTER);
  imageMode(CENTER);   // so images are drawn from the middle
  
  // load player images
  playerSprites = new PImage[3];
  playerSprites[0] = loadImage("monster_green.png");
  playerSprites[1] = loadImage("monster_yellow.png");
  playerSprites[2] = loadImage("monster_blue.png");
  
  // load background images
  bgGame = loadImage("gamebackground.jpg");
  bgWin  = loadImage("winbackground.jpg");
  bgLose = loadImage("losebackground.jpg");
  
  // load sounds
  jumpSound = new SoundFile(this, "jump.wav");
  winSound  = new SoundFile(this, "win.wav");
  loseSound = new SoundFile(this, "lose.wav");



  // make sure they fit the window
  bgGame.resize(width, height);
  bgWin.resize(width, height);
  bgLose.resize(width, height);


  // resize them so they are close to the player size
  for (int i = 0; i < playerSprites.length; i++) {
    playerSprites[i].resize(200, 0);  // 60 px tall, keep aspect ratio
  }

  initGame();   // set up everything for a new run
}

// This function resets the player and platforms.
// I call this at the start, and also when restarting after win or lose.
void initGame() {
  gameState = STATE_PLAY;
  
  // reset world scrolling and progress
  worldSpeed = 1.0;
  progress = 0;
  
  // randomly pick one character sprite for this run
  currentSpriteIndex = int(random(playerSprites.length));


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

  image(bgGame, width/2, height/2);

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
  // horizontal movement when keys are held
  if (leftHeld) {
    player.moveLeft();
  }
  if (rightHeld) {
    player.moveRight();
  }
  
  // update player position and gravity
  player.update();
  
  // world shift
  // If the player goes above 1/3 of the screen and is moving up,
  // keep the player at that height and move all platforms down.
  float cameraThreshold = height / 3.0;
  float cameraShift = 0;

  if (player.pos.y < cameraThreshold && player.vel.y < 0) {
    // how much need to move the world down
    cameraShift = cameraThreshold - player.pos.y;

    // keep the player at the threshold so looks like the camera moves up
    player.pos.y = cameraThreshold;
  }
  
  // add scrolling distance to progress (for win condition)
  progress += cameraShift + worldSpeed;

  if (progress >= WIN_DISTANCE) {
    gameState = STATE_WIN;
    winSound.play(); //play win sound
  }
  
  // update all platforms, and check landing
  for (Platform p : platforms) {
    // natural falling speed of the world
    p.y += worldSpeed;

    
    // move platforms down when the camera shifts
    p.y += cameraShift;
    
    p.update();
    
    // check if player lands on this platform
    if (player.isFalling() && player.isLandingOn(p)) {
      player.landOn(p); 
    }
  }
  // remove platforms that are far below the screen
  for (int i = platforms.size() - 1; i >= 0; i--) {
    Platform p = platforms.get(i);
    // if the top of the platform is well below the bottom of the screen
    if (p.y - p.h / 2.0 > height + 60) {
      platforms.remove(i);
    }
  }

  // add new platforms above the highest one to keep enough platforms
  int targetCount = 10;  // how many platforms we want to keep in the world

  while (platforms.size() < targetCount) {
    // find the current highest platform (smallest y)
    float highestY = height;
    for (Platform p : platforms) {
      if (p.y < highestY) {
        highestY = p.y;
      }
    }

    // place a new platform above the highest one
    float gapY = 80;  // vertical gap between platforms
    float newY = highestY - gapY;

    float newX = random(60, width - 60);  // random horizontal position
    platforms.add(new Platform(newX, newY));
  }
}



// Draw everything
void displayGame() {
  for (Platform p : platforms) {
    p.display();
  }
  player.display();
}


// Simple WIN screen
void showWinScreen() {

  // Draw the win background
  image(bgWin, width/2, height/2);

  // Add a dark transparent overlay for readability
  noStroke();
  fill(0, 0, 0, 120);
  rect(width/2, height/2, width, height);

  // Draw the enlarged player sprite
  pushMatrix();

  // Character position on the win screen
  float charX = width/2;
  float charY = height/2 + 60;
  translate(charX, charY);

  // Scale up
  float winScale = 1.35;
  scale(winScale, winScale);

  if (!player.facingRight) {
    scale(-1, 1);
  }

  float yOffset = spriteYOffset[currentSpriteIndex];

  // Draw the chosen character sprite
  image(playerSprites[currentSpriteIndex], 0, -yOffset);

  popMatrix();


  // smiling face
  float faceX = width/2 + 85;
  float faceY = height/2 - 5;


  // face layer
  stroke(0);
  strokeWeight(2);
  fill(255);

  // Eyes
  ellipse(faceX - 10, faceY - 8, 12, 12);
  ellipse(faceX + 10, faceY - 8, 12, 12);

  // Mouth (smile)
  noFill();
  arc(faceX, faceY + 10, 32, 20, 0, PI);
}





// Simple LOSE screen
void showLoseScreen() {

  // Draw the lose background
  image(bgLose, width/2, height/2);

  // Add a dark transparent overlay for readability
  noStroke();
  fill(0, 0, 0, 120);
  rect(width/2, height/2, width, height);


  // Draw the enlarged and tilted player sprite
  pushMatrix();

  // Position for lose screen
  float charX = width/2;
  float charY = height/2 + 60;
  translate(charX, charY);

  // Tilt the character to look like it fell
  rotate(radians(-20));

  // Scale up
  float loseScale = 1.35;
  scale(loseScale, loseScale);

  // Keep direction
  if (!player.facingRight) {
    scale(-1, 1);
  }

  // Character offset
  float yOffset = spriteYOffset[currentSpriteIndex];

  // Draw sprite
  image(playerSprites[currentSpriteIndex], 0, -yOffset);

  popMatrix();

  // sad face

  float faceX = width/2 + 85;
  float faceY = height/2 - 5;


  // face layer
  stroke(0);
  strokeWeight(2);
  fill(255);

  // Eyes
  ellipse(faceX - 10, faceY - 8, 12, 12);
  ellipse(faceX + 10, faceY - 8, 12, 12);

  // Sad mouth
  noFill();
  arc(faceX, faceY + 18, 32, 20, PI, TWO_PI);
}





// Handle input
void keyPressed() {

  if (gameState == STATE_PLAY) {

    // mark keys as held for continuous movement
    if (keyCode == LEFT) {
      leftHeld = true;
    } 
    else if (keyCode == RIGHT) {
      rightHeld = true;
    }

    // jump when space or up is pressed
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

// when the key is released, stop moving in that direction
void keyReleased() {
  if (keyCode == LEFT) {
    leftHeld = false;  // no longer holding left key
  } 
  else if (keyCode == RIGHT) {
    rightHeld = false;  // no longer holding right key
  }
}




// Player class
class Player {

  // only store position for now
  PVector pos;
  PVector vel;
  // velocity controls how the player moves every frame
  // vel.y changes because of gravity and jumping
  float size = 60;
  float gravity = 0.5;  // gravity pulls the player downward each frame
  float jumpPower = -10; // a negative value means moving upward in Processing
  
  // is the player standing on a platform?
  boolean onGround = false;
  
  // which way the character is facing
  boolean facingRight = true;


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
      loseSound.play();   // play lose sound
      // if player falls too far = lose
      gameState = STATE_LOSE;
    }

    // keep the player inside the screen horizontally
    pos.x = constrain(pos.x, size/2, width - size/2);
  }
  
  // called from updateGame() to place the player on top of a platform
  void landOn(Platform p) {
    float top = p.y - p.h / 2.0;

    // place the player so that the bottom of the square touches the platform top
    pos.y = top - size / 2.0;

    // stop falling and mark as on the ground
    vel.y = 0;
    onGround = true;
  }

  
  // is the player moving downward?
  boolean isFalling() {
    return vel.y > 0;
  }


  // check if the player should land on this platform
  boolean isLandingOn(Platform p) {
    // horizontal overlap: player x inside the platform width
    float halfPW = p.w / 2.0;
    boolean withinX = pos.x > p.x - halfPW && pos.x < p.x + halfPW;

    // platform top edge (because rectMode(CENTER))
    float top = p.y - p.h / 2.0;

    // player bottom edge: this frame and previous frame
    float bottom = pos.y + size/2;
    float bottomPrev = pos.y - vel.y + size/2;

    // player was above the platform top, now passed or touched it, and is falling
    boolean crossingY = (bottomPrev <= top) && (bottom >= top) && (vel.y >= 0);

    // only land when both X and Y conditions are true
    return withinX && crossingY;
  }


  void moveLeft() {
    pos.x -= 5;
    facingRight = false;   // now the player is facing left
  }

  void moveRight() {
    pos.x += 5;
    facingRight = true;    // now the player is facing right
  }


// jump only when standing on ground
  void jump() {
    if (onGround) {
      vel.y = jumpPower;
      onGround = false;   // once we jump, we are not on the ground anymore
      jumpSound.play();  //play jump sound
    }
  }

 void display() {
   // draw the selected sprite, flip it when facing left
    pushMatrix();
    translate(pos.x, pos.y);

    if (!facingRight) {
      // flip horizontally around the center
      scale(-1, 1);
    }

    // choose offset based on which sprite we are using
    float yOffset = spriteYOffset[currentSpriteIndex];

    // lift (or lower) the image a bit so the feet sit on the platform
    image(playerSprites[currentSpriteIndex], 0, -yOffset);

    popMatrix();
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
  fill(80, 160, 255, 170);

  // thick white outline
  stroke(255);
  strokeWeight(3);

  // rounded rectangle platform
  rect(x, y, w, h, 6);
  }
}
