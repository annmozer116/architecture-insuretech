# 1. ОЧИСТКА
echo "1. Очистка старого..."
minikube stop 2>/dev/null || true
minikube delete 2>/dev/null || true
sleep 3

# 2. Запустить кластер
minikube start --driver=docker --addons=metrics-server \
sleep 30

# 4. NAMESPACE
echo "4. Создание namespace..."
kubectl create namespace scaletest 2>/dev/null || true

# 6. ОБРАЗ ПРИЛОЖЕНИЯ
echo "6. Сборка Docker образа..."
eval $(minikube docker-env)
cd scaletestapp
docker build -t scaletestapp:latest .
cd ../

# 7. ПРИЛОЖЕНИЕ
echo "7. Запуск приложения..."
kubectl apply -n scaletest -f manifests/scaletestapp/deployment.yaml
sleep 15

# scaletestapp
# scaletest-svc

# ПРИМЕНИМ HPA
kubectl apply -f manifests/hpa.yaml
#Проверка
kubectl get hpa scaletestapp-hpa -n scaletest 