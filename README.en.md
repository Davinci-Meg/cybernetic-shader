# Cybernetic Shader

Real-time cybernetics visualizer powered by GLSL fragment shaders.

Includes both a WebGL 2.0 version (browser) and a TouchDesigner GLSL TOP version.

![BIO-MESH](biomesh_no_mouse.png)
![DATA STREAM](datastream_no_mouse.png)

## Modes

| Key | Mode | Description |
|-----|------|-------------|
| `1` | BIO-MESH | Organic neural-network patterns using FBM warp noise |
| `2` | DATA STREAM | Multi-layered Matrix-style data stream |

## Web Version

Open `index.html` in any WebGL 2.0 compatible browser.

### Keyboard Controls

| Key | Action |
|-----|--------|
| `1` / `2` | Switch mode |
| `Tab` | Cycle modes |
| `+` / `-` | Adjust speed |
| `]` / `[` | Adjust brightness |
| `.` / `,` | Hue shift |

## TouchDesigner Version

The `td/` directory contains a GLSL TOP pixel shader and an automated setup script.

### Files

- `td/cybernetic_shader.glsl` — Pixel shader
- `td/td_setup.py` — Network builder script

### Setup

1. Place this repository inside your TouchDesigner project folder
2. Open the Textport (`Alt+T`) and paste the contents of `td/td_setup.py`
3. The output will appear on the `cybernetic_out` Null TOP

### Uniform Parameters

| Uniform | Type | Default | Description |
|---------|------|---------|-------------|
| `uTime` | float | `absTime.seconds` | Time (automatic) |
| `uMode` | int | 0 | 0: BIO-MESH, 1: DATA STREAM |
| `uIntensity` | float | 0.7 | Brightness |
| `uColorShift` | float | 0.0 | Hue shift (radians) |
| `uSpeed` | float | 1.0 | Animation speed |

## Tech Stack

- GLSL ES 3.00 / WebGL 2.0
- TouchDesigner GLSL TOP (Desktop GLSL 3.30+)
- Simplex Noise / FBM / SDF / ACES Tonemapping

## License

MIT
