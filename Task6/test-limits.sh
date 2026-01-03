#!/bin/bash

# Настройки
URL="http://localhost:8080/"
TOTAL_REQUESTS=30
DELAY=0.1
HOST_IP=$(ip route get 1 | awk '{print $7}' | head -1)
echo "Host IP: $HOST_IP"

echo "=== Тест ограничения 10 запросов в минуту ==="
echo "URL: $URL"
echo "Всего запросов: $TOTAL_REQUESTS"
echo "Задержка между запросами: ${DELAY}с"
echo ""

# Счетчики
success=0
rate_limited=0
errors=0

echo "Отправляем запросы..."
echo "---------------------"

for i in $(seq 1 $TOTAL_REQUESTS); do
    # Делаем запрос
    response=$(curl -s -w "%{http_code}" -o /dev/null $URL/)
    status_code=$?
    
    # Обрабатываем результат
    if [ $status_code -eq 0 ]; then
        if [ $response -eq 200 ]; then
            echo "Запрос $i: ✅ 200 OK"
            ((success++))
        elif [ $response -eq 429 ]; then
            echo "Запрос $i: 🔴 429 Rate Limited"
            ((rate_limited++))
        else
            echo "Запрос $i: ⚠️  $response"
            ((errors++))
        fi
    else
        echo "Запрос $i: ❌ Ошибка curl"
        ((errors++))
    fi
    
    # Задержка между запросами
    sleep $DELAY
done

echo ""
echo "=== Результаты ==="
echo "Успешных (200): $success"
echo "Ограничено (429): $rate_limited"
echo "Ошибок: $errors"
echo ""

# Проверяем ожидаемый результат
if [ $rate_limited -gt 0 ]; then
    echo "✅ Rate limiting работает! Получены ошибки 429"
else
    echo "⚠️  Не получено ошибок 429. Проверьте конфигурацию."
fi