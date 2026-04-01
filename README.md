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

## 安装依赖

```bash
# Ubuntu/Debian
sudo apt install -y curl jq

# CentOS/RHEL
sudo yum install -y curl jq

# macOS
brew install curl jq
```

## 使用方法

### Bash 脚本
```bash
./scripts/yongxiu_weather_report.sh
```

### Python 脚本
```bash
python3 scripts/get_weather.py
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

...
```

## 定时任务

### 系统 Cron
```bash
0 6 * * * /path/to/yongxiu-weather/scripts/yongxiu_weather_report.sh
```

### OpenClaw Cron
```bash
openclaw cron create --name "yongxiu_weather" --cron "0 6 * * *" --tz "Asia/Shanghai" --message "查询永修天气预报"
```

## 数据来源

使用 [wttr.in](https://wttr.in) 免费天气 API，基于 World Weather Online 数据。

## 许可证

MIT License

## 作者

Created by Clawdbot