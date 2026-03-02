# Cybernetic Shader

**[English](README.en.md)**

GLSLフラグメントシェーダーによるリアルタイム サイバネティクス ビジュアライザー。

WebGL 2.0 版（ブラウザ）と TouchDesigner GLSL TOP 版の両方を収録。

![BIO-MESH](biomesh_no_mouse.png)
![DATA STREAM](datastream_no_mouse.png)

## モード

| キー | モード | 概要 |
|------|--------|------|
| `1` | BIO-MESH | FBMワープノイズによる有機的な神経網パターン |
| `2` | DATA STREAM | マトリックス風の多層データストリーム |

## Web版

`index.html` をブラウザで開くだけで動作します（WebGL 2.0 対応ブラウザが必要）。

### キーボード操作

| キー | 操作 |
|------|------|
| `1` / `2` | モード切替 |
| `Tab` | モード順送り |
| `+` / `-` | スピード調整 |
| `]` / `[` | 明るさ調整 |
| `.` / `,` | 色相シフト |

## TouchDesigner版

`td/` ディレクトリに GLSL TOP 用のシェーダーとセットアップスクリプトを収録。

### ファイル

- `td/cybernetic_shader.glsl` — ピクセルシェーダー
- `td/td_setup.py` — ネットワーク自動構築スクリプト

### セットアップ

1. TouchDesigner のプロジェクトフォルダにこのリポジトリを配置
2. Textport（`Alt+T`）を開き、`td/td_setup.py` の内容を貼り付けて実行
3. `cybernetic_out` Null TOP に映像が出力される

### Uniform パラメータ

| Uniform | 型 | デフォルト | 説明 |
|---------|----|-----------|------|
| `uTime` | float | `absTime.seconds` | 時間（自動） |
| `uMode` | int | 0 | 0: BIO-MESH, 1: DATA STREAM |
| `uIntensity` | float | 0.7 | 明るさ |
| `uColorShift` | float | 0.0 | 色相シフト（ラジアン） |
| `uSpeed` | float | 1.0 | アニメーション速度 |

## 技術スタック

- GLSL ES 3.00 / WebGL 2.0
- TouchDesigner GLSL TOP（デスクトップ GLSL 3.30+）
- Simplex Noise / FBM / SDF / ACES トーンマッピング

## ライセンス

MIT
