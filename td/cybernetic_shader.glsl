// ============================================================
// Cybernetic Shader - TouchDesigner GLSL TOP Pixel Shader
// ============================================================
//
// WebGL版 index.html のフラグメントシェーダーをTD GLSL TOPに移植。
//
// 変換ポイント:
//   - #version / precision 宣言: 削除（TD自動管理）
//   - u_resolution: uTDOutputInfo.res.zw で代替
//   - UV座標: vUV.st を使用
//   - 出力: TDOutputSwizzle() でラップ
//   - uniform名: camelCase に統一
//
// Required uniforms (Custom Parameters or Vectors page):
//   uTime       (float) - absTime.seconds
//   uIntensity  (float) - default 0.7
//   uColorShift (float) - default 0.0
//   uMode       (int)   - 0: BIO-MESH, 1: DATA STREAM
//   uSpeed      (float) - default 1.0
// ============================================================

uniform float uTime;
uniform float uIntensity;
uniform float uColorShift;
uniform int   uMode;
uniform float uSpeed;

// ============================================================
// Color Palette
// ============================================================
#define NEON_CYAN   vec3(0.0, 0.898, 1.0)
#define BIO_GREEN   vec3(0.063, 0.725, 0.506)
#define PLASMA_PINK vec3(0.925, 0.282, 0.6)
#define DEEP_VOID   vec3(0.039, 0.055, 0.09)

// ============================================================
// Noise
// ============================================================

float hash21(vec2 p) {
    p = fract(p * vec2(234.34, 435.345));
    p += dot(p, p + 34.23);
    return fract(p.x * p.y);
}

vec3 _snoise_permute(vec3 x) {
    return mod(((x * 34.0) + 1.0) * x, 289.0);
}

float snoise(vec2 v) {
    const vec4 C = vec4(0.211324865405187, 0.366025403784439, -0.577350269189626, 0.024390243902439);
    vec2 i = floor(v + dot(v, C.yy));
    vec2 x0 = v - i + dot(i, C.xx);
    vec2 i1 = (x0.x > x0.y) ? vec2(1.0, 0.0) : vec2(0.0, 1.0);
    vec4 x12 = x0.xyxy + C.xxzz;
    x12.xy -= i1;
    i = mod(i, 289.0);
    vec3 p = _snoise_permute(_snoise_permute(i.y + vec3(0.0, i1.y, 1.0)) + i.x + vec3(0.0, i1.x, 1.0));
    vec3 m = max(0.5 - vec3(dot(x0, x0), dot(x12.xy, x12.xy), dot(x12.zw, x12.zw)), 0.0);
    m = m * m; m = m * m;
    vec3 x = 2.0 * fract(p * C.www) - 1.0;
    vec3 h = abs(x) - 0.5;
    vec3 ox = floor(x + 0.5);
    vec3 a0 = x - ox;
    m *= 1.79284291400159 - 0.85373472095314 * (a0 * a0 + h * h);
    vec3 g;
    g.x = a0.x * x0.x + h.x * x0.y;
    g.yz = a0.yz * x12.xz + h.yz * x12.yw;
    return 130.0 * dot(m, g);
}

float fbm(vec2 p, int octaves) {
    float value = 0.0;
    float amplitude = 0.5;
    for (int i = 0; i < octaves; i++) {
        value += amplitude * snoise(p);
        p *= 2.0;
        amplitude *= 0.5;
    }
    return value;
}

// ============================================================
// SDF / Utility
// ============================================================

float sdSegment(vec2 p, vec2 a, vec2 b) {
    vec2 pa = p - a, ba = b - a;
    float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
    return length(pa - ba * h);
}

float glow(float d, float intensity) {
    return intensity / (d * d + 0.001);
}

vec3 rgb2hsv(vec3 c) {
    vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
    vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
    vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
    float d = q.x - min(q.w, q.y);
    return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + 1e-10)), d / (q.x + 1e-10), q.x);
}

vec3 hsv2rgb(vec3 c) {
    vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
    vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
    return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}

vec3 hueShift(vec3 col, float shift) {
    vec3 hsv = rgb2hsv(col);
    hsv.x = fract(hsv.x + shift / 6.28318);
    return hsv2rgb(hsv);
}

// ============================================================
// Mode 0: BIO-MESH
// ============================================================
vec3 modeBioMesh(vec2 uv) {
    float t = uTime * uSpeed;

    float pulse = sin(t * 2.0) * 0.5 + 0.5;
    float pulseStrength = 0.65 * pulse;

    vec2 p = uv * 3.0;
    p += vec2(pulseStrength * 0.2);

    float warp1 = fbm(p + vec2(t * 0.1), 4);
    float warp2 = fbm(p + vec2(warp1) * 1.5 + vec2(t * 0.15), 4);
    float warp3 = fbm(p + vec2(warp2) * 1.5 + vec2(t * 0.05), 4);
    float organic = fbm(p + vec2(warp3) * 2.0, 5);

    float branch = 1.0;
    vec2 bp = uv * 5.0;
    for (int i = 0; i < 5; i++) {
        float fi = float(i);
        vec2 offset = vec2(snoise(vec2(fi * 1.7, t * 0.2)), snoise(vec2(fi * 2.3 + 10.0, t * 0.15)));
        float seg = sdSegment(bp + offset, vec2(snoise(vec2(fi, t * 0.1)) * 2.0), vec2(snoise(vec2(fi + 5.0, t * 0.1)) * 2.0));
        branch = min(branch, seg);
    }
    float vein = smoothstep(0.15, 0.0, branch) * 0.8;

    vec3 col = mix(DEEP_VOID, BIO_GREEN, organic * 0.7 + 0.3);
    col = mix(col, NEON_CYAN, vein * 0.6);
    float highlight = smoothstep(0.7, 1.0, organic + pulseStrength * 0.3);
    col = mix(col, PLASMA_PINK, highlight * 0.4);
    col *= 0.8 + pulseStrength * 0.4;
    col = hueShift(col, uColorShift);
    col *= uIntensity;
    return col;
}

// ============================================================
// Mode 1: DATA STREAM
// ============================================================

float getCharPixel(float charSeed, int x, int y) {
    if (x < 0 || x >= 5 || y < 0 || y >= 5) return 0.0;
    return step(0.5, hash21(vec2(charSeed * 127.1 + float(x) * 13.7, float(y) * 17.3 + charSeed * 43.1)));
}

vec3 modeDataStream(vec2 uv) {
    float t = uTime * uSpeed;
    float numColumns = 40.0;
    vec3 finalColor = DEEP_VOID * 0.1;

    for (int layer = 0; layer < 3; layer++) {
        float fl = float(layer);
        float brightness, scale;
        if (layer == 0) { brightness = 0.3; scale = 0.5; }
        else if (layer == 1) { brightness = 0.6; scale = 0.7; }
        else { brightness = 1.0; scale = 1.0; }

        float cols = numColumns * scale;
        float cellWidth = 1.0 / cols;
        float cellHeight = cellWidth;

        vec2 scaledUv = uv;
        scaledUv.x += fl * 0.05;

        float colId = floor(scaledUv.x / cellWidth);
        float colFrac = fract(scaledUv.x / cellWidth);
        float colSeed = hash21(vec2(colId, fl * 100.0));
        float fallSpeed = 1.0 + colSeed * 3.0;
        float fallOffset = t * fallSpeed + colSeed * 100.0;

        float rowPos = scaledUv.y / cellHeight + fallOffset;
        float rowId = floor(rowPos);
        float rowFrac = fract(rowPos);

        float charSeed = hash21(vec2(colId, rowId + fl * 50.0));
        float pixel = getCharPixel(charSeed, int(colFrac * 5.0), int(rowFrac * 5.0));

        float headRow = floor(fallOffset + 1.0 / cellHeight);
        float distFromHead = headRow - rowId;
        float fade = 1.0 - clamp(distFromHead / 20.0, 0.0, 1.0);
        fade *= fade;
        float isHead = smoothstep(2.0, 0.0, distFromHead);

        vec3 charColor = mix(BIO_GREEN, NEON_CYAN, isHead * 0.8);
        float cellDist = length(vec2(colFrac - 0.5, rowFrac - 0.5) * 2.0);
        float glowAmount = glow(cellDist, 0.3) * isHead;

        vec3 layerColor = charColor * pixel * fade * brightness;
        layerColor += NEON_CYAN * glowAmount * fade * brightness * 0.3;
        if (distFromHead < 0.0) layerColor = vec3(0.0);
        finalColor += layerColor;
    }

    float sparkle = step(0.98, hash21(uv * 50.0 + vec2(t)));
    finalColor += NEON_CYAN * sparkle * 0.2;
    finalColor = hueShift(finalColor, uColorShift);
    finalColor *= uIntensity;
    return finalColor;
}

// ============================================================
// Post-processing
// ============================================================
vec3 aces(vec3 x) {
    return clamp((x * (2.51 * x + 0.03)) / (x * (2.43 * x + 0.59) + 0.14), 0.0, 1.0);
}

vec3 applyPostFX(vec3 col, vec2 uv) {
    // Bloom approximation
    float luminance = dot(col, vec3(0.2126, 0.7152, 0.0722));
    col += col * max(luminance - 0.7, 0.0) / 0.301 * 0.5;

    // Chromatic aberration
    float caDist = length(uv - 0.5);
    col.r *= 1.0 + caDist * 0.15;
    col.b *= 1.0 - caDist * 0.15;

    // Scanlines - gl_FragCoord.y は TD でも有効、解像度は uTDOutputInfo.res.w を使用
    col *= 1.0 - sin(gl_FragCoord.y * 3.14159 * 400.0 / uTDOutputInfo.res.w) * 0.08;

    // Vignette
    float vigDist = dot(uv - 0.5, uv - 0.5);
    col *= smoothstep(0.6, 0.2, vigDist);

    // Film grain - 解像度は uTDOutputInfo.res.zw を使用
    float grain = hash21(uv * uTDOutputInfo.res.zw + vec2(uTime * 100.0)) * 2.0 - 1.0;
    col += col * grain * 0.03;

    return aces(col);
}

// ============================================================
// Main
// ============================================================
void main() {
    // TD GLSL TOP では vUV.st で正規化UV座標を取得
    vec2 uv = vUV.st;

    vec3 col = (uMode == 0) ? modeBioMesh(uv) : modeDataStream(uv);

    // TDOutputSwizzle() で TD の出力フォーマットに合わせる
    fragColor = TDOutputSwizzle(vec4(applyPostFX(col, uv), 1.0));
}
