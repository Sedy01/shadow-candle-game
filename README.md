# Shadow Candle — RISC-V Assembly Game

Shadow Candle is a terminal-based survival game written entirely in RISC-V assembly.

The player must find a match, light the candle, and avoid a chasing shadow. If the shadow gets too close too many times, the player's fear reaches 100 and the game ends.

## Gameplay

- '@' — Player
- 'S' — Shadow enemy
- 'm' — Match
- 'c' — Candle
- '#' — Wall
- '.' — Empty tile

The player moves around a user-selected grid. First, the player must collect the match. Then while avoiding the shadow, the player must reach the candle to win.

## Controls

| Key | Action |
|---|---|
| W | Move up |
| A | Move left |
| S | Move down |
| D | Move right |
| R | Restart |
| Q | Quit |

Controls are case-insensitive.

## Features

- Written completely in RISC-V assembly
- User-selected grid size from 6x6 to 20x20
- Randomized player, match, candle, and shadow placement
- Collision detection with walls
- Shadow enemy that moves toward the player
- Fear system with win/loss conditions
- Replay system with same-size or new-size restart options
- HUD showing fear, match status, and candle status

## How to Run

This project is intended to run in a RISC-V simulator that supports the standard educational 'ecall' services used for console input/output.

Open:

src/shadow_candle.s

## User Guide

A full user guide is included here:

docs/user_guide.pdf
