#!/usr/bin/env python3
"""
永修天气预报查询工具
提供未来三天详细天气信息，包含早中晚气温、穿衣建议等
"""

import json
import subprocess
import sys
from datetime import datetime
import os

def get_weather_data():
    """获取永修天气数据"""
    try:
        # 使用 curl 获取 JSON 格式天气数据
        result = subprocess.run(
            ['curl', '-s', 'wttr.in/永修?format=j1'],
            capture_output=True,
            text=True,
            check=True
        )
        return json.loads(result.stdout)
    except subprocess.CalledProcessError as e:
        print(f"获取天气数据失败: {e}", file=sys.stderr)
        return None
    except json.JSONDecodeError as e:
        print(f"解析天气数据失败: {e}", file=sys.stderr)
        return None

def get_clothing_advice(temp):
    """根据温度返回穿衣建议"""
    if temp >= 25:
        return "👕 穿衣建议: 短袖、短裤、轻薄衣物，注意防晒"
    elif temp >= 20:
        return "👔 穿衣建议: 长袖衬衫、薄外套，早晚可加薄外套"
    elif temp >= 15:
        return "🧥 穿衣建议: 长袖+薄外套，早晚较凉需加衣"
    elif temp >= 10:
        return "🧣 穿衣建议: 毛衣+外套，注意保暖"
    elif temp >= 5:
        return "🧥 穿衣建议: 厚外套+毛衣，注意防寒"
    else:
        return "🧤 穿衣建议: 羽绒服+保暖内衣，严防寒冷"

def format_weather_report(weather_data):
    """格式化天气报告"""
    if not weather_data:
        return "❌ 无法获取天气数据"
    
    # 设置时区
    os.environ['TZ'] = 'Asia/Shanghai'
    
    current_time = datetime.now().strftime('%Y-%m-%d %H:%M:%S')
    location = "永修"
    
    # 解析今日天气
    today = weather_data['weather'][0]
    today_date = today['date']
    today_max_temp = int(today['maxtempC'])
    today_min_temp = int(today['mintempC'])
    
    # 获取早中晚具体时间点数据
    def get_hourly_data(hourly_list, time_str):
        for hour_data in hourly_list:
            if hour_data['time'] == time_str:
                return {
                    'temp': int(hour_data['tempC']),
                    'condition': hour_data['weatherDesc'][0]['value'].strip(),
                    'humidity': hour_data['humidity'],
                    'wind': hour_data['windspeedKmph']
                }
        return None
    
    morning_data = get_hourly_data(today['hourly'], '600')
    noon_data = get_hourly_data(today['hourly'], '1200')
    evening_data = get_hourly_data(today['hourly'], '1800')
    
    # 明日天气
    tomorrow = weather_data['weather'][1]
    tomorrow_date = tomorrow['date']
    tomorrow_max_temp = int(tomorrow['maxtempC'])
    tomorrow_min_temp = int(tomorrow['mintempC'])
    tomorrow_condition = get_hourly_data(tomorrow['hourly'], '1200')['condition']
    
    # 后天天气
    day_after = weather_data['weather'][2]
    day_after_date = day_after['date']
    day_after_max_temp = int(day_after['maxtempC'])
    day_after_min_temp = int(day_after['mintempC'])
    day_after_condition = get_hourly_data(day_after['hourly'], '1200')['condition']
    
    # 雨天和紫外线提醒
    noon_hourly = get_hourly_data(today['hourly'], '1200')
    rain_chance = int(noon_hourly.get('chanceofrain', 0))
    uv_index = int(today.get('uvIndex', 0))
    
    # 构建报告
    report = f"""🌤️ 永修天气预报报告
📅 生成时间: {current_time}
📍 位置: {location}
==============================

📆 今日 ({today_date})
🌡️  温度范围: {today_min_temp}°C ~ {today_max_temp}°C
"""
    
    if morning_data:
        report += f"""
🌅 早晨 (6:00)
   温度: {morning_data['temp']}°C
   天气: {morning_data['condition']}
   湿度: {morning_data['humidity']}%
   风速: {morning_data['wind']} km/h
"""
    
    if noon_data:
        report += f"""
☀️  中午 (12:00)
   温度: {noon_data['temp']}°C
   天气: {noon_data['condition']}
   湿度: {noon_data['humidity']}%
   风速: {noon_data['wind']} km/h
"""
    
    if evening_data:
        report += f"""
🌆 傍晚 (18:00)
   温度: {evening_data['temp']}°C
   天气: {evening_data['condition']}
   湿度: {evening_data['humidity']}%
   风速: {evening_data['wind']} km/h
"""
    
    report += f"""
📆 明日 ({tomorrow_date})
🌡️  温度范围: {tomorrow_min_temp}°C ~ {tomorrow_max_temp}°C
   天气: {tomorrow_condition}

📆 后天 ({day_after_date})
🌡️  温度范围: {day_after_min_temp}°C ~ {day_after_max_temp}°C
   天气: {day_after_condition}

💡 穿衣指数建议:
{get_clothing_advice(today_max_temp)}
"""
    
    if rain_chance > 50:
        report += "☔ 雨天提醒: 今天有较高降雨概率，请携带雨具\n"
    elif rain_chance > 30:
        report += "🌧️  雨天提醒: 今天可能有小雨，建议关注天气变化\n"
    
    if uv_index >= 6:
        report += "☀️  紫外线提醒: 紫外线较强，请注意防晒\n"
    elif uv_index >= 3:
        report += "🌤️  紫外线提醒: 紫外线中等，户外活动注意防护\n"
    
    report += """
📊 数据来源: wttr.in (World Weather Online)
⏰ 更新频率: 每天早上6点自动更新"""
    
    return report

def main():
    """主函数"""
    weather_data = get_weather_data()
    report = format_weather_report(weather_data)
    print(report)

if __name__ == "__main__":
    main()