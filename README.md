<p align="center"><img src="icon.png"/></p>

# Starter Kit Racing

This package includes a basic template for a racing game in Godot 4.6. Includes features like;

- Arcade-like vehicle controls
- Smoke effect
- GridMap based track creation
- 3D Models & sounds _(CC0 licensed)_

### Screenshot

<p align="center"><img src="screenshots/screenshot.png"/></p>

### Starting a race

Choose **开始游戏** (Start), select a truck or motorcycle and a circuit, then choose **出发** (Drive). The garage previews the vehicle and shows the selected track from above. **设置** (Settings) saves master volume and fullscreen preferences between sessions.

Navigate with the arrow keys or D-pad. Enter or the bottom face button confirms a selection. Escape or the right face button goes back in menus. During a race, press Escape or the controller’s Start/Options button to pause, resume, or return to the main menu.

### 蒙扎长环 · Monza-inspired circuit

The third course card opens a 599-unit park circuit. Build speed on the start/finish straight, brake for the first chicane, then link the two woodland rights. The last change of direction leads onto the back straight and a sweeping turn back to the grid. The layout adapts Monza’s rhythm to the game's vehicles. [Formula 1 circuit guide](https://www.formula1.com/en/racing/2026/italy)

### 上海国际 · Shanghai circuit

Choose the fourth course card for a 1,380-unit lap. The opening right tightens into a spiral before the switchback. Carry speed through the middle-sector sweepers and unwind the steering early on the long back straight. Brake for the hairpin before returning past the red grandstand. The centerline is scaled and the tightest apexes widened for the game's vehicles. [Shanghai layout data](https://github.com/bacinger/f1-circuits/blob/master/circuits/cn-2004.geojson) · [Formula 1 circuit guide](https://www.formula1.com/en/information/china-shanghai-interational-circuit-shanghai.7ESK3ZQ5DHqihx3DpPZKWL)

### Controls

| Action | Keyboard | Gamepad (Xbox / PlayStation) |
| --- | --- | --- |
| Accelerate | W or ↑ | RT / R2, or A / Cross |
| Brake, then reverse | S or ↓ | LT / L2, or B / Circle |
| Switch between overhead and rear chase camera | C | Y / Triangle |
| Steer | A and D, or ← and → | Left stick or D-pad left/right |

The stick and triggers provide proportional control. The D-pad and face buttons apply full input.

### Instructions

#### 1. How to adjust the track?

Select the 'GridMap' node and place pre-made tiles in the world.

#### 2. How to change the car model?

Choose one of the included vehicles in the project (for example 'vehicle-truck-yellow.glb') and drag it into the project as a child of 'Container'. Then change the name to 'Model'.

#### 3. How to add custom car models?

Follow the same steps as seen above but make sure your model has the following children;

- `body` The body of the vehicle

- `wheel-front-left` The front left wheel of the vehicle

- `wheel-front-right` The front right wheel of the vehicle

- `wheel-back-left` The back left wheel of the vehicle

- `wheel-back-right` The back right wheel of the vehicle

#### 4. How to change from a car to a motorcycle?

Remove the 'Vehicle' node from the main scene. Find the 'vehicle-motorcycle.tscn' scene and place it in your main scene, make sure to adjust the 'View' node to target the new vehicle.

### License

MIT License

Copyright (c) 2026 Kenney

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

Assets included in this package (2D sprites, 3D models and sound effects) are [CC0 licensed](https://creativecommons.org/publicdomain/zero/1.0/)

The skid sound effect was made by [Landeplage](https://github.com/Landeplage) and is also CC0 licensed
