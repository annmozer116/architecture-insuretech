# Динамическое масштабирование контейнеров

## Нагрузочное тестирование с HPA по Memory
- HPA манифест: manifests/hpa.yaml

Для тестирования используется [образ тестового приложения](https://github.com/yandex-practicum/scaletestapp/pkgs/container/scaletestapp)

Оно предоставляет два ресурса:
```GET /``` — получение идентификатора пода;
```GET /metrics``` — получение метрик в формате Prometheus.
Метрика ```http_requests_total``` возвращает количество запросов для метода получения идентификатора пода.

Сетап python окружения
```
python3 -m venv scaling
source scaling/bin/activate
pip install locust
```
Python 3.14.0


### Запуск
1. Запускаем приложение
```
bash start-app.sh
```
Скрипт:
- перезапускает кластер minikube
- собирает scaletestapp
- деплоит manifests/scaletestapp/deployment.yaml (deployment + service)
- применяет manifests/hpa.yaml

2. Запускаем locust (в директории Task2)
```
source scaling/bin/activate
locust
```
3. В отдельном терминале открываем port-forwarding
```
kubectl port-forward -n scaletest svc/scaletest-svc 8080:80
```
4. Дашборд кластера
```
minikube dashboard
```

Приложение доступно по: http://localhost:8080
Losut UI: http://localhost:8089
Minikube Dashboard: http://127.0.0.1:64248

4. Запускаем тест, наблюдаем результат

![Намерение на увеличение](./screen-1.png)
![Увеличение до двух подов](./screen-2.png)
![События](./screen-3.png)

## Нагрузочное тестирование с HPA по RPS
Описаны дополнительные манифесты:
- Service-monitor для сбора метрик с подов: Task2/manifests/service-monitor.yaml
- Конфиг мапа для преобразования метрики в RPS: Task2/manifests/prometheus-values.yaml
- HPA для RPS: Task2/manifests/hpa-rps.yaml

### Запуск
1. Запускаем приложение
```
bash start-app-rps.sh
```
Скрипт:
- перезапускает кластер minikube с повышенными лимитами
- собирает scaletestapp
- деплоит manifests/scaletestapp/deployment-with-metrics.yaml (deployment + service)
- применяет manifests/hpa-rps.yaml

2. Запускаем locust (в директории Task2)
3. В отдельных терминалах открываем port-forwarding
```
kubectl port-forward -n scaletest svc/scaletest-svc 8080:80
kubectl port-forward -n monitoring svc/prometheus-kube-prometheus-prometheus 9090:9090
minikube dashboard
```
Приложение доступно по: http://localhost:8080
Losut UI: http://localhost:8089
Minikube Dashboard: http://127.0.0.1:64248
Prometheus: http://localhost:9090

4. Обновим страницу с приложением пару раз и проверим наличие метрики в UI Prometheus

![Метрика в Prometheus](./screen-5.png)

5. Наблюдать за масштабированием можно с помощью команды
```
kubectl get hpa scaletestapp-rps-hpa -n scaletest -w
```
5. Запускаем тест на Locust и наблюдаем результат

Параметры теста:
- Number of users: 30
- Rump Up users: 5
- Avg RPS: 10

![Скейлинг по RPS](./screen-rps-hpa.png)


# Полезные команды
Если Minikube уже был запущен без metrics-server, его можно активировать отдельно:
```
minikube addons enable metrics-server
```

Проверить статус metrics-server
```
kubectl get deployment metrics-server -n <наименование namespace>    
```

Форсированное удаление
```
kubectl delete namespace scaletest --grace-period=0 --force
kubectl delete deployment scaletest-deployment --grace-period=0 --force
kubectl delete all --all -n monitoring
```

Обновление конфигурации Prometheus 
```
helm upgrade prometheus-adapter prometheus-community/prometheus-adapter \
   --namespace monitoring \
   -f manifests/prometheus-values.yaml
```