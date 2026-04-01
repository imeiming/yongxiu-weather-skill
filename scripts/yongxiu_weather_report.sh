#!/bin/bash
# 永修天气预报脚本
# 专为永修地区设计的详细天气查询工具

set -e

# 设置时区
export TZ=Asia/Shanghai

# 获取当前日期时间
CURRENT_TIME=$(date '+%Y-%m-%d %H:%M:%S')
LOCATION="永修"

# 获取JSON格式天气数据
WEATHER_DATA=$(curl -s "wttr.in/$LOCATION?format=j1")

# 解析今日天气 (索引0)
TODAY_DATE=$(echo "$WEATHER_DATA" | jq -r '.weather[0].date')
TODAY_MAX_TEMP=$(echo "$WEATHER_DATA" | jq -r '.weather[0].maxtempC')
TODAY_MIN_TEMP=$(echo "$WEATHER_DATA" | jq -r '.weather[0].mintempC')

# 获取早中晚具体时间点的温度 (6:00, 12:00, 18:00)
MORNING_TEMP=$(echo "$WEATHER_DATA" | jq -r '.weather[0].hourly[] | select(.time == "600") | .tempC')
NOON_TEMP=$(echo "$WEATHER_DATA" | jq -r '.weather[0].hourly[] | select(.time == "1200") | .tempC')
EVENING_TEMP=$(echo "$WEATHER_DATA" | jq -r '.weather[0].hourly[] | select(.time == "1800") | .tempC')

# 获取天气状况描述
MORNING_CONDITION=$(echo "$WEATHER_DATA" | jq -r '.weather[0].hourly[] | select(.time == "600") | .weatherDesc[0].value')
NOON_CONDITION=$(echo "$WEATHER_DATA" | jq -r '.weather[0].hourly[] | select(.time == "1200") | .weatherDesc[0].value')
EVENING_CONDITION=$(echo "$WEATHER_DATA" | jq -r '.weather[0].hourly[] | select(.time == "1800") | .weatherDesc[0].value')

# 获取湿度和风速
MORNING_HUMIDITY=$(echo "$WEATHER_DATA" | jq -r '.weather[0].hourly[] | select(.time == "600") | .humidity')
MORNING_WIND=$(echo "$WEATHER_DATA" | jq -r '.weather[0].hourly[] | select(.time == "600") | .windspeedKmph')
NOON_HUMIDITY=$(echo "$WEATHER_DATA" | jq -r '.weather[0].hourly[] | select(.time == "1200") | .humidity')
NOON_WIND=$(echo "$WEATHER_DATA" | jq -r '.weather[0].hourly[] | select(.time == "1200") | .windspeedKmph')
EVENING_HUMIDITY=$(echo "$WEATHER_DATA" | jq -r '.weather[0].hourly[] | select(.time == "1800") | .humidity')
EVENING_WIND=$(echo "$WEATHER_DATA" | jq -r '.weather[0].hourly[] | select(.time == "1800") | .windspeedKmph')

# 明日天气 (索引1)
TOMORROW_DATE=$(echo "$WEATHER_DATA" | jq -r '.weather[1].date')
TOMORROW_MAX_TEMP=$(echo "$WEATHER_DATA" | jq -r '.weather[1].maxtempC')
TOMORROW_MIN_TEMP=$(echo "$WEATHER_DATA" | jq -r '.weather[1].mintempC')
TOMORROW_CONDITION=$(echo "$WEATHER_DATA" | jq -r '.weather[1].hourly[] | select(.time == "1200") | .weatherDesc[0].value')

# 后天天气 (索引2)
DAY_AFTER_DATE=$(echo "$WEATHER_DATA" | jq -r '.weather[2].date')
DAY_AFTER_MAX_TEMP=$(echo "$WEATHER_DATA" | jq -r '.weather[2].maxtempC')
DAY_AFTER_MIN_TEMP=$(echo "$WEATHER_DATA" | jq -r '.weather[2].mintempC')
DAY_AFTER_CONDITION=$(echo "$WEATHER_DATA" | jq -r '.weather[2].hourly[] | select(.time == "1200") | .weatherDesc[0].value')

# 穿衣指数建议函数
get_clothing_advice() {
    local temp=$1
    if [ "$temp" -ge 25 ]; then
        echo "👕 穿衣建议: 短袖、短裤、轻薄衣物，注意防晒"
    elif [ "$temp" -ge 20 ]; then
        echo "👔 穿衣建议: 长袖衬衫、薄外套，早晚可加薄外套"
    elif [ "$temp" -ge 15 ]; then
        echo "🧥 穿衣建议: 长袖+薄外套，早晚较凉需加衣"
    elif [ "$temp" -ge 10 ]; then
        echo "🧣 穿衣建议: 毛衣+外套，注意保暖"
    elif [ "$temp" -ge 5 ]; then
        echo "🧥 穿衣建议: 厚外套+毛衣，注意防寒"
    else
        echo "🧤 穿衣建议: 羽绒服+保暖内衣，严防寒冷"
    fi
}

# 根据今日最高温度给出穿衣建议
CLOTHING_ADVICE=$(get_clothing_advice "$TODAY_MAX_TEMP")

# 雨天提醒
RAIN_CHANCE=$(echo "$WEATHER_DATA" | jq -r '.weather[0].hourly[] | select(.time == "1200") | .chanceofrain')
UV_INDEX=$(echo "$WEATHER_DATA" | jq -r '.weather[0].uvIndex')

# 构建报告
REPORT="🌤️ 永修天气预报报告
📅 生成时间: $CURRENT_TIME
📍 位置: $LOCATION
==============================

📆 今日 ($TODAY_DATE)
🌡️  温度范围: ${TODAY_MIN_TEMP}°C ~ ${TODAY_MAX_TEMP}°C

🌅 早晨 (6:00)
   温度: ${MORNING_TEMP}°C
   天气: $MORNING_CONDITION
   湿度: ${MORNING_HUMIDITY}%
   风速: ${MORNING_WIND} km/h

☀️  中午 (12:00)
   温度: ${NOON_TEMP}°C
   天气: $NOON_CONDITION
   湿度: ${NOON_HUMIDITY}%
   风速: ${NOON_WIND} km/h

🌆 傍晚 (18:00)
   温度: ${EVENING_TEMP}°C
   天气: $EVENING_CONDITION
   湿度: ${EVENING_HUMIDITY}%
   风速: ${EVENING_WIND} km/h

📆 明日 ($TOMORROW_DATE)
🌡️  温度范围: ${TOMORROW_MIN_TEMP}°C ~ ${TOMORROW_MAX_TEMP}°C
   天气: $TOMORROW_CONDITION

📆 后天 ($DAY_AFTER_DATE)
🌡️  温度范围: ${DAY_AFTER_MIN_TEMP}°C ~ ${DAY_AFTER_MAX_TEMP}°C
   天气: $DAY_AFTER_CONDITION

💡 穿衣指数建议:
$CLOTHING_ADVICE
"

if [ "$RAIN_CHANCE" -gt 50 ]; then
    REPORT+="☔ 雨天提醒: 今天有较高降雨概率，请携带雨具
"
elif [ "$RAIN_CHANCE" -gt 30 ]; then
    REPORT+="🌧️  雨天提醒: 今天可能有小雨，建议关注天气变化
"
fi

if [ "$UV_INDEX" -ge 6 ]; then
    REPORT+="☀️  紫外线提醒: 紫外线较强，请注意防晒
"
elif [ "$UV_INDEX" -ge 3 ]; then
    REPORT+="🌤️  紫外线提醒: 紫外线中等，户外活动注意防护
"
fi

REPORT+="
📊 数据来源: wttr.in (World Weather Online)
⏰ 更新频率: 每天早上6点自动更新"

echo "$REPORT"