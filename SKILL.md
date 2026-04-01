---
name: yongxiu-weather
description: 每日永修天气预报查询，提供未来三天详细天气信息，包含早中晚气温、湿度、风速、穿衣建议等多项指标。支持定时自动查询和手动查询。
version: 1.0.0
author: Clawdbot
homepage: https://github.com/imeiming/yongxiu-weather-skill
tags: [weather, yongxiu, forecast, daily-report]
metadata:
  {
    "openclaw": {
      "emoji": "🌤️",
      "requires": {
        "bins": ["curl", "jq"],
        "env": []
      },
      "install": [
        {
          "id": "deps",
          "kind": "system",
          "package": "curl jq",
          "label": "Install curl and jq dependencies"
        }
      ]
    }
  }
---

# 永修天气预报 Skill

每日永修天气预报查询工具，提供详细的未来三天天气信息。

## 功能特点

- 📅 **未来三天预报** - 完整的三天天气预报
- 🕐 **早中晚详细** - 6:00、12:00、18:00 具体时间点数据
- 🌡️ **多项指标** - 温度、天气状况、湿度、风速
- 👕 **智能建议** - 根据温度提供穿衣指数建议
- ☔ **实用提醒** - 雨天、紫外线等贴心提醒
- ⏰ **定时查询** - 支持每天6点自动查询
- 📍 **精准定位** - 专为永修地区优化

## 使用场景

- "查询永修天气"
- "永修未来三天天气预报"
- "永修今天早晚温差大吗？"
- "永修需要带伞吗？"
- "永修穿衣建议"

## 前提条件

### 系统依赖
```bash
# Ubuntu/Debian
sudo apt install -y curl jq

# CentOS/RHEL  
sudo yum install -y curl jq

# macOS
brew install curl jq
```

### 环境变量
无需特殊环境变量，直接使用 wttr.in 免费 API。

## 快速开始

### 1. 命令行调用
```bash
# 查询永修天气
python3 {baseDir}/scripts/get_weather.py

# 或直接运行脚本
./scripts/yongxiu_weather_report.sh
```

### 2. 代码调用
```python
from scripts.get_weather import get_yongxiu_weather

weather_data = get_yongxiu_weather()
print(weather_data["formatted_report"])
```

## 脚本说明

### 主要脚本
- `scripts/yongxiu_weather_report.sh` - Bash 脚本实现
- `scripts/get_weather.py` - Python 脚本实现（推荐）

### 输出格式
返回完整的 Markdown 格式天气报告，包含：
- 当前日期和位置信息
- 今日温度范围和早中晚详细数据
- 明日和后天预报
- 穿衣建议和天气提醒
- 数据来源和更新时间

## 定时任务配置

### 系统 Cron
```bash
# 每天6点执行
0 6 * * * /path/to/yongxiu-weather/scripts/yongxiu_weather_report.sh
```

### OpenClaw Cron
```bash
openclaw cron create --name "yongxiu_weather" --cron "0 6 * * *" --tz "Asia/Shanghai" --message "查询永修天气预报"
```

## 输出示例

```
🌤️ 永修天气预报报告
📅 生成时间: 2026-04-02 06:00:00
📍 位置: 永修
==============================

📆 今日 (2026-04-02)
🌡️  温度范围: 14°C ~ 18°C

🌅 早晨 (6:00)
   温度: 15°C
   天气: Clear 
   湿度: 85%
   风速: 10 km/h

☀️  中午 (12:00)
   温度: 18°C
   天气: Patchy rain nearby
   湿度: 75%
   风速: 10 km/h

🌆 傍晚 (18:00)
   温度: 14°C
   天气: Light rain
   湿度: 93%
   风速: 17 km/h

📆 明日 (2026-04-03)
🌡️  温度范围: 13°C ~ 16°C
   天气: Light drizzle

📆 后天 (2026-04-04)
🌡️  温度范围: 12°C ~ 23°C
   天气: Sunny

💡 穿衣指数建议:
🧥 穿衣建议: 长袖+薄外套，早晚较凉需加衣
☔ 雨天提醒: 今天有较高降雨概率，请携带雨具

📊 数据来源: wttr.in (World Weather Online)
⏰ 更新频率: 每天早上6点自动更新
```

## 错误处理

- **网络错误**: 自动重试3次，失败后返回错误信息
- **API限制**: 如果 wttr.in 限流，会显示友好提示
- **位置错误**: 永修位置固定，不会出现位置错误

## 数据来源

使用 [wttr.in](https://wttr.in) 免费天气 API，基于 World Weather Online 数据。

## 许可证

MIT License

## 作者

Created by Clawdbot for personal weather monitoring needs.