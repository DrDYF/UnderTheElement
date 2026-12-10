# ASCII 图稿

- `characters/player.txt`：玩家的 `idle`、`walk`、`attack`、`hit` 和 `death`。
- `enemies/sentinel.txt`：用于对比轮廓的普通敌人及其待机动画，不是正式敌人设定。
- `environment/`：矿洞、岩台、封闭机械门与独立的量子脉冲动画。

每个 `::clip 名称 帧率 loop|once` 定义一个动画，`::frame` 后逐行绘制一帧。只使用可打印 ASCII，前导空格与空行会保留，制表符不合法。空格始终透明，短行右端自然留空。同一动画的脚底或重心应尽量对齐同一个位置，避免播放时跳动。

`scripts/presentation/ascii_sprite.gd` 用一个 `Node2D` 绘制整个 Sprite。Godot 的位置、缩放和 `z_index` 用于摆放与叠层；`pivot` 定义锚点，`playback_speed` 独立控制帧率，`0` 暂停。`foreground` / `background` 是有字形的默认颜色，`foreground_by_glyph` / `background_by_glyph` 可按字符覆盖，透明色可用于只画字符格底色。场景和角色分别读取自己的文本，渲染器不包含移动、碰撞或伤害规则。字体来自系统，不随项目再分发。

如果以后要导出 Demo，在 Godot 导出预设的非资源文件筛选中包含 `assets/ascii/**/*.txt`；编辑器运行不需要额外设置。

实际运行截图可用本地 Godot 重新生成（不可加 `--headless`）：

```powershell
& 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe' --path . --script res://tests/capture_ascii_demo.gd -- res://.godot/ascii-demo-captures
```
