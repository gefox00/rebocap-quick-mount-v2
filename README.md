# Rebocap Quick Mount V2.5 α — watch lug experiment

Rebocap 15点トラッカー用の、純正ベルトループを利用する着脱式マウンタと交換式TPUバンド。非公式の試作設計。V1の挿抜形状を維持し、V2.1αの実物試験で判明したヒンジとピンの課題を修正する。既存ソースへのパッチではなく、既知の仕様を基に新規記述した。保持部の寸法確認・比較には旧版CADを使用した（厳密な第三者隔離型クリーンルーム監査ではない）。外部ライブラリ・外部STLへの依存なし。

## 実物試作サンプル（V2.1α）

![Rebocap Quick Mount V2.1α 実物試作](docs/images/prototype-v2.1-alpha.webp)

黒色PLAマウンタと白色TPU95Aバンドを組み合わせた初期試作機。トラッカーの挿抜抵抗は良好で、逆さにしても自重で脱落しないことを確認した。硬質側ヒンジの軸穴には改善の余地があり、写真は部分的に軸を通した状態。V2.4αのハニカムバンド・六角ピン実装前の参考写真であり、動的保持力や耐久性は未検証。

## V2.5 ラグ統合（実験ブランチ）

硬質マウンタ側を外側2節、バンド側を中央1節に変更。保持部の形状は変更せず、背面にラグを追加して横幅48 mmに収める。縦置き（閉じた端をベッド側）を既定とする。上側ラグのオーバーハングにはサポートが必要な場合がある。軸の抜け止め、回転範囲、装着強度、サポートレス量産性は未検証。旧V2.4のバンドとの互換性はない。

独立試験片 `cad/experiments/v2.5/lug_coupon.scad` は初期案として保存。統合形状を試験するには `cad/rebocap.scad` の `hinge_trials` と `hinge_soft` を使用。穴径は試験片のX方向順に2.1、2.2、2.3 mm。

## 確定仕様 / 試作仕様

| 部位 | 仕様 |
|---|---|
| 保持部（変更禁止） | 48×45×13 mm、背面3、端壁3、リップ9、長さ22.5、出口テーパー4、ループ壁3、横隙間0.25、深さ隙間0.20 |
| マウンタ | PLAを暫定採用。外形48×45×18.8 mm（縦置き時48×18.8×45 mm）、PETGは後で比較 |
| ヒンジ | 1.75 mmフィラメント軸、軸長19.8 mm暫定、外径5.4、幅20、ピボット間42.6、保持部背面と軸中心の距離3.1 |
| 硬質側 | 外側2節（各4.6 mm）、穴2.2 mm暫定（2.1/2.2/2.3比較）、入口面取り0.3、一括貫通、隙間各0.4、締まり穴なし |
| TPU側 | 中央1節（10 mm）、穴2.0 mm、平置き用ティアドロップ、根元テーパー |
| バンド | TPU95A、幅20、厚2.4、端部のソリッド40 mm目安、長さ可変 |
| 穴 | 六角対辺6、角R0.5、隔壁1.5、ピッチ7.5。調整穴は中央列、軽量化穴は中間の千鳥列 |
| ピン | シングル一体式、軸5/5.5、頭対辺6.3/6.5/6.7、首2.6、頭高さ2、根元補強0.8 |
| 胸・腰 | 純正20 mm面ファスナー用TPUアダプタ（開口22×4） |

短いバンドは中間メッシュを自動省略。調整穴はソリッド端部に置く機能穴として例外扱い。ダブルピン・別体PETGピンは不採用、腕時計型バックルも削除。脱落防止蓋と軸抜け止めは今回のFIX対象外で未実装。現段階では装着して激しく動く用途に使わず、机上で保持・軸・ピンを検証すること。人体への締め過ぎにも注意。

## 使い方

OpenSCAD 2021.01以降で `cad/rebocap.scad` を開き、Customizerの `part`、`body`、寸法を選ぶ。F6でレンダー、STLを出力。`assembly` は伸ばした状態の確認専用（複数素材一括印刷向けではない）。

```bash
openscad -o mount.stl -D 'part="mount"' cad/rebocap.scad
openscad -o wrist_female.stl -D 'part="female"' -D 'body="wrist"' cad/rebocap.scad
python tools/export.py --full --workers 2
```

身体プリセットは手200、手首170、前腕264、上腕300、足250、足首230、すね330、大腿550 mm。胸・腰は純正ベルト方式。これらは仮の周長で、個人の実測を `circumference` に入力する。長さは平面展開の近似（曲率・締め代・伸びは未補正）、`male_length`・`female_length`・`hole_count` で上書き可能。短い試験片は雄45/雌64 mm、調整穴1個で出力。初回の実装では手首以下などの短い仕様に合わせ調整穴数を変更可能とした。

## 印刷・試験順

| STL | 材料 | 確認 |
|---|---|---|
| hinge_trials / hinge_hard_2.1, 2.2, 2.3 | PLA | 1.75軸を通す。外側2節の同軸性と無理のない挿入 |
| hinge_soft | TPU95A | 2.0 mm穴径、軸の回転、硬質側との組合せ |
| hole_coupon / pin_coupon | TPU95A | 穴とピンの挿抜。刻印1/2は軸5/5.5、末尾1/2/3は頭6.3/6.5/6.7 |
| mesh_coupon / plain_coupon | TPU95A | 120 mm同士の曲げ・肌触り・裂けの比較 |
| male_short / female_short | TPU95A | 短尺・単穴の確認 |
| mount / mount_flat | PLA | 保持部の再現、平置きと縦置き比較 |
| male / female / 各身体部位 | TPU95A | 周長、固定、調整範囲 |
| torso / keeper | TPU95A | 純正面ファスナー用アダプタ、任意の余りベルト保持ループ |

TPUは平置き、既存の転写プレート・同心円インフィルを起点にする。硬質マウンタは縦置きが既定（円形穴）、平置き用ティアドロップ穴も選択可能。平置き時は背面が浮くためサポートが必要。必要に応じてサポートをスライサーで設定し、異材サポートのフラッシング不足に注意。ヒンジ試験片で先に穴径を確定する。軸は仮止めで、実使用には抜け止めと脱落防止蓋の設計・試験が必要。

## 検証

`python -m pip install numpy trimesh` の後 `python tests/validate_meshes.py`。STLの水密性、面の向き、ソリッド数、Z=0、保持部・マウンタの外形を検査する。物理的な嵌合、耐久性、安全性を保証するものではない。

## 公開について

非公式プロジェクト。Rebocapとは無関係。商標は各権利者に帰属。旧版STLは同梱しない。実物試作写真は作者提供の参考資料。

大腿などの長尺バンドはプリンタの造形範囲を確認し、必要に応じて斜め配置すること。V2.5αの実際のスライス・印刷・装着試験は未実施。tests/validation-results.txt は旧V2.4の履歴。

## ライセンス / Licence

設計ソース（OpenSCAD・試験片を含む）、生成したSTL・3MF、付属コードおよび設計文書は **CERN-OHL-W-2.0** で公開します。正式な条件は [LICENSE](LICENSE) と [NOTICE](NOTICE) を参照してください。商用利用・改造・再配布はライセンスの条件に従って可能です。実物写真と第三者の商標はこのライセンスの対象外です。

### 販売時のお願い / Commercial sales

本設計を使用した造形品や改造品を BOOTH 等で販売する場合は、販売開始前に作者（gefox00）へ [GitHub Issues](https://github.com/gefox00/rebocap-quick-mount-v2/issues) などでご一報ください。どのような形で活用されるか把握するためのお願いです。事前許可制ではなく、CERN-OHL-W-2.0 に追加の義務や制限を課すものではありません。

Hardware design sources (including experiments), generated CAD/STL/3MF files, supporting source code and design documentation are licensed under CERN-OHL-W-2.0. Prototype photographs and third-party trademarks are excluded. If you plan to sell printed parts or modified products based on this project, please contact the maintainer (gefox00) before starting sales. This is a voluntary request, not an additional licence condition or requirement for prior approval. Commercial use remains permitted under the licence.

## STL配布

このブランチではGitHub Actionsで全35種類を生成・検証し、V2.5専用アーティファクトとして配布する。mainへの自動コミットは行わない。手元での再生成は上記のexport.pyを使用。
