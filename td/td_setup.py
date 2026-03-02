"""
Cybernetic Shader - TouchDesigner ネットワーク構築スクリプト

使い方:
  1. TD の Textport (Alt+T) にこのスクリプト全体をペーストして実行
  2. または TD MCP の td_execute で実行
  3. .glsl ファイルのパスを GLSL_FILE_PATH で指定（デフォルトはプロジェクトフォルダ内）

生成されるネットワーク:
  /cybernetic_pixel   (Text DAT)  - ピクセルシェーダーソース
  /cybernetic_shader  (GLSL TOP)  - メインシェーダー
  /cybernetic_out     (Null TOP)  - 出力参照用
"""

import os

# ============================================================
# 設定
# ============================================================

# .glsl ファイルパス（環境に合わせて変更）
GLSL_FILE_PATH = os.path.join(project.folder, 'td', 'cybernetic_shader.glsl')

# 出力解像度
RES_W = 1920
RES_H = 1080

# ネットワーク配置
BASE_X = 0
BASE_Y = 0
SPACING_X = 250

# ============================================================
# 既存ノード削除（再実行対応）
# ============================================================

for name in ['cybernetic_pixel', 'cybernetic_shader', 'cybernetic_out']:
    existing = op('/' + name)
    if existing is not None:
        existing.destroy()

# ============================================================
# Step 1: Text DAT（ピクセルシェーダーソース）
# ============================================================

pixel_dat = op('/').create(textDAT, 'cybernetic_pixel')
pixel_dat.nodeX = BASE_X
pixel_dat.nodeY = BASE_Y

# .glsl ファイルから読み込み
if os.path.exists(GLSL_FILE_PATH):
    with open(GLSL_FILE_PATH, 'r', encoding='utf-8') as f:
        pixel_dat.text = f.read()
    print(f'[OK] Pixel shader loaded from: {GLSL_FILE_PATH}')
else:
    pixel_dat.text = '// ERROR: .glsl file not found at: ' + GLSL_FILE_PATH
    print(f'[WARN] .glsl file not found: {GLSL_FILE_PATH}')
    print('       Text DAT を手動で編集してシェーダーコードを貼り付けてください。')

# ============================================================
# Step 2: GLSL TOP
# ============================================================

glsl = op('/').create(glslTOP, 'cybernetic_shader')
glsl.nodeX = BASE_X + SPACING_X
glsl.nodeY = BASE_Y

# ピクセルシェーダー DAT を指定
glsl.par.pixeldat = pixel_dat

# 解像度設定（9 = Custom Resolution）
glsl.par.outputresolution = 9
glsl.par.resolutionw = RES_W
glsl.par.resolutionh = RES_H

# ============================================================
# Step 3: Uniform パラメータ設定（Vectors ページ）
# ============================================================
# GLSL TOP の Vectors 1 ページで uniform 値を設定。
# uniname0〜 に uniform 名、value0x〜 に値・式をマッピング。
#
# 注: TD バージョンによってパラメータ名が異なる場合があります。
#      エラーが出た場合は TD の GLSL TOP → Vectors 1 タブで
#      手動設定してください。

uniforms = [
    # (index, name, value_or_expr, is_expr)
    (0, 'uTime',       'absTime.seconds', True),
    (1, 'uIntensity',  0.7,               False),
    (2, 'uColorShift', 0.0,               False),
    (3, 'uSpeed',      1.0,               False),
    (4, 'uMode',       0,                 False),
]

for idx, name, val, is_expr in uniforms:
    try:
        setattr(glsl.par, f'uniname{idx}', name)
        par_val = getattr(glsl.par, f'value{idx}x')
        if is_expr:
            par_val.expr = val
        else:
            par_val.val = val
        print(f'[OK] Uniform {idx}: {name} = {val}')
    except AttributeError as e:
        print(f'[WARN] Uniform {idx} ({name}): パラメータ設定失敗 - {e}')
        print(f'       GLSL TOP の Vectors ページで手動設定してください。')

# ============================================================
# Step 4: Null TOP（出力参照用）
# ============================================================

null_out = op('/').create(nullTOP, 'cybernetic_out')
null_out.nodeX = BASE_X + SPACING_X * 2
null_out.nodeY = BASE_Y

# ============================================================
# Step 5: 接続
# ============================================================

null_out.inputConnectors[0].connect(glsl)
print('[OK] cybernetic_shader -> cybernetic_out 接続完了')

# ============================================================
# Step 6: エラーチェック
# ============================================================

# GLSL TOPのコンパイル状態を確認
ui.redraw()  # 強制再描画でコンパイルをトリガー

if glsl.errors():
    print('\n[ERROR] GLSL コンパイルエラー:')
    print(glsl.errors())
    print('\nシェーダーコードを確認してください。')
else:
    print('\n[OK] シェーダーコンパイル成功')

if glsl.warnings():
    print(f'[WARN] 警告: {glsl.warnings()}')

# ============================================================
# 完了
# ============================================================

print('\n' + '=' * 50)
print('Cybernetic Shader セットアップ完了')
print('=' * 50)
print(f'  解像度: {RES_W} x {RES_H}')
print(f'  シェーダー: {pixel_dat.path}')
print(f'  GLSL TOP:   {glsl.path}')
print(f'  出力:       {null_out.path}')
print()
print('操作:')
print('  uMode = 0: BIO-MESH')
print('  uMode = 1: DATA STREAM')
print('  uIntensity, uColorShift, uSpeed で調整可能')
