# 无尽故事 · AI 连载模拟器（网页版）

一个纯前端的 AI 互动小说游戏：随机/自定义开局，三选一推动剧情，带长期记忆、章节推进、多角色语音朗读。

## 在线玩

https://prince521.github.io/endless-story/

打开后点右上角 ⚙ → 二选一：

**A. 云端 API（零安装，按 token 计费）**
- 通道选「云端 API」
- 填 Base URL / Key / 模型名，点「测试连接」
- 支持任何 OpenAI 兼容接口，默认已填 DeepSeek：
  - Base URL: `https://api.deepseek.com/v1`
  - 模型名: `deepseek-flash`（可点「检测可用模型」自动拉取）
- Key 只存在浏览器本地，不会上传

**B. 本地模型（免费，用自己显卡）**

前提：这台电脑装了 [Ollama](https://ollama.com)，并拉过模型：

```powershell
ollama pull gemma4:12b      # 或更小的 qwen2.5:7b
```

然后点下面两个链接，把文件下到**同一个文件夹**，双击 `enable-local-ollama.bat`：

- [enable-local-ollama.bat](https://prince521.github.io/endless-story/enable-local-ollama.bat)
- [allow-web-ollama.ps1](https://prince521.github.io/endless-story/allow-web-ollama.ps1)

（右键 →「链接另存为」保存；如果 Windows 提示被阻止，右键文件 → 属性 → 勾「解除锁定」）

脚本会：设置 `OLLAMA_ORIGINS` → 重启 Ollama → 自动验证。
（Ollama 默认只允许 localhost，外部站点会 403，这一步就是放行本站。）

完成后在网页 ⚙ 里选「本地 Ollama」→ 保存。浏览器若弹「允许访问本地网络」，点允许。

> 网页调用的是 `127.0.0.1:11434` —— **谁打开网页，就用谁的电脑上的 Ollama**，与本仓库作者无关。
> 手机/平板不行（https 页面访问局域网 http 会被浏览器拦），手机请用局域网便携版。

## 功能

- 开局：一句话梗概 / 随机组合（题材 × 元素 × 风格标签，可设权重）/ 详细设定
- 剧情：每回合 3 个带风险提示的选项，也可自由输入行动
- 状态：生命 / 理智 / 金钱 / 物品 / 标记 / 关系 / 地点 / 天数
- 长期记忆：每回合一句话要点 + 关键事实，每 8 回合自动压缩，可玩几百回合
- 章节：每 12 回合收幕开新章，也可手动推进
- 语音：多角色分音色朗读，当前句高亮，可只听对话、全局变速
- 手柄：方向键选、A 确认、B 收起选项、Start 全屏、Y 语音
- 全屏：按钮或 F 键
- 手机：竖屏选项默认收起，正文占满屏幕
- 存档：自动存本地 + 手动导入导出 JSON
- 联网：每回合可用百度检索资料辅助写作（可选）

> 联网检索依赖本机后端（`/search`），在 GitHub Pages 上会静默失败，不影响主线。

## 自建部署

仓库根目录就是站点根目录，直接 fork 后开 Pages 即可。
若改了域名，记得把新域名加进 Ollama 白名单：

```powershell
[Environment]::SetEnvironmentVariable('OLLAMA_ORIGINS','https://你的域名','User')
```

## 说明

- 本页面是纯静态资源，不含任何密钥
- 进度存在浏览器 localStorage；换设备请用「导出 / 导入」
