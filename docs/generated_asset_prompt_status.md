# NEON MEMORIES 素材索引

以[正式素材清單](../assets/asset_manifest.json)查檔名、來源及雜湊。清單記錄檔案是否齊全，實際出現時機仍要核對遊戲程式。早期候選、未採用稿與正式稿可能同時留在生成目錄。

## 圖片與提示詞

| 要查的內容 | 入口 |
|---|---|
| 角色的 12 人、50 種表情 | [立繪預覽](character_portrait_review_2026_09_08.html) · [統一規格](character_portrait_unification_2026_09_08.md) · [正式提示詞](../assets/generated/prompts/image_gen_character_unification_2026_09_08.jsonl) |
| 第一章場景、物證與插畫 | [重製提示詞](ch1_missing_background_evidence_image_prompts.md) · [地點與物證圖示](ch1_locationization_evidence_image_prompts.md) |
| 其他章節與介面 | [提示詞目錄](../assets/generated/prompts/) · [逐檔使用位置](../assets/asset_manifest.json) |
| 鷹眼與行動力外框 | [生成規格與重試原稿](../assets/generated/prompts/image_gen_energy_hud_fixed_frame_2026_09_08.json) · [格位與驗收](energy_hud_fix_2026_09_08.md) |

- 原始生成圖與處理後來源留在 `assets/generated/`，遊戲使用 `assets/sprites/` 下的副本。根據清單的 `runtime`、`source`、`raw` 和 `prompt_record` 追查對應關係。不可僅憑內容相同刪除其中一份。
- 角色去背使用 [prepare_character_portrait.ps1](../tools/prepare_character_portrait.ps1)。能量框使用 [prepare_energy_hud.ps1](../tools/prepare_energy_hud.ps1) 處理綠幕底圖。[十格元件](../scripts/ui/segmented_energy_bar.gd) 只需要一張 512 × 96 外框。
- 完整對話框的 [原始設計](../assets/generated/prompts/image2_ui.jsonl) 指定 1280 × 240 不透明底圖，遊戲使用紅色立繪框與藍色文字區，選項由 Godot 繪製。後來的[透明介面製作紀錄](../assets/generated/prompts/image_gen_ui_transparent_2026_04_30.jsonl)也列了同名目標，與實際檔案的透明度不同，不能據此判斷所有介面都是透明圖。

## 音訊與驗證

- [配樂來源](../assets/audio/bgm/LICENSE.md) · [音效授權](../assets/audio/sfx/LICENSE.md) · [環境音製作](../assets/audio/atmosphere/LICENSE.md) · [早期三首配樂試聽](music_selection_2026_09_08.html)
- 在專案根目錄執行 `python -B tools/audit_assets.py`，核對素材來源與雜湊。缺少獨立原稿紀錄的既有圖片仍須單獨追溯。新增或替換素材後，另執行 `python -B tests/test_data_integrity.py` 核對遊戲引用和互動。
- [素材保存規劃](asset_storage_refactor_2026_09_08.md) · [早期清理結果](cleanup_completed_2026_09_08.md) · [舊音效試聽決策](energy_drain_and_audio_2026_09_08.md) · [家庭記憶](homecoming_update_2026_09_08.md) · [早期擴充](story_p1_completed_2026_09_08.md)
