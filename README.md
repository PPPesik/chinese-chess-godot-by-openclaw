## 中国象棋 - Godot 4.x 项目

### 项目结构

```
chinese_chess/
├── project.godot          # Godot项目配置
├── Main.tscn             # 主场景
├── Main.gd               # 主逻辑（游戏循环、UI）
├── game/
│   ├── GameState.gd      # 游戏状态管理
│   └── Rules.gd          # 走法规则
├── ai/
│   ├── MCTS.gd           # 蒙特卡洛树搜索
│   └── Evaluator.gd      # 局面评估
├── ui/
│   └── Board.tscn        # 棋盘UI
└── icon.svg              # 图标
```

### 操作说明

1. 用 Godot 4.2+ 打开此目录
2. 点击 Play 或按 F5 运行
3. 点击己方棋子选中，再点击目标位置走子
4. AI 持红方（先手），玩家持黑方（后手）

### AI 对战

- 使用蒙特卡洛树搜索（MCTS）
- 模拟次数：10000 次/步
- 评估函数：考虑子力价值、位置价值、攻势评估
