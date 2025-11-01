# Simple Dino ASM

A simple dinosaur obstacle game written in 8086 Assembly.  
This project was created using **EMU8086** and works **only in DOSBox**.

---

## Screenshots


![Game Start](assets/start_game.png)  
![Jumping Dino](assets/jump_dino.png)  
![Game Over](assets/game_over.png)  

---

## How to Run

1. Install DOSBox: [https://www.dosbox.com](https://www.dosbox.com)  
2. Open DOSBox and mount the project folder:

3. Assemble the code with EMU8086 (if needed):
emu8086 mycode.asm


4. Run the compiled game:
mycode.com



**Important:** The game will only run in DOSBox or similar DOS emulators.

---

## Controls

- Press `SPACE` to make the dino jump.

---

## Overview

- The game uses **graphics mode 0x13** to draw the dinosaur and obstacles directly to video memory.  
- The **dino sprite** is drawn with `draw_dino` and erased with `draw_dino_black`.  
- Obstacles are drawn with `move_obstacle`.  
- Jump logic is handled by `jump_dino_main`.  
- Collision detection is implemented in `check_collision_x` and `check_collision_y`.  
- Simple delay loops control the game speed (`delay_loop`).  

The game demonstrates basic **assembly graphics**, **keyboard input handling**, and **game loop logic**.

---

## Customizable Settings

At the top of the assembly file, there are several values you can modify to change the game’s behavior and appearance:

- **obstacle_height** – Height of obstacles in pixels. Increasing this makes obstacles taller.
- **jump_height** – Maximum jump height of the dinosaur in pixels. Higher values allow the dino to jump higher.
- **speed** – Game speed. Larger values slow down the game, smaller values make it faster.
- **obstacle_color** – Color of the obstacles. Use hexadecimal VGA color codes (e.g., 0x1F for bright blue).
- **ground_color** – Color of the ground. Use hexadecimal VGA color codes.
- **game_text** – Message displayed when the dinosaur collides with an obstacle. Default is "game over".

---

## Notes

- No external or licensed libraries are included.  
- All code is written in **EMU8086 assembly**.  
- Only tested in DOSBox.  
- Place screenshots in the `assets/` folder.

---

## License

MIT License © 2025 Volkan Demirörs