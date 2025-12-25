# kubectl delete all --all -n monitoring

helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
# 1. Добавить репозиторий prometheus-community

helm repo update

# 2. Установить Prometheus и Grafana (kube-prometheus-stack)
helm install prometheus prometheus-community/kube-prometheus-stack \
  --namespace monitoring \
  --create-namespace \
  --set prometheus.prometheusSpec.serviceMonitorSelectorNilUsesHelmValues=false

kubectl --namespace monitoring get pods -l "release=prometheus"
#Пояснение: Флаг serviceMonitorSelectorNilUsesHelmValues=false позволяет Prometheus обнаруживать ServiceMonitor'ы из всех namespace.

kubectl apply -f manifests/service-monitor.yaml

# kubectl logs -n monitoring prometheus-kube-prometheus-operator-84c499c9fd-z5bnl --previous
echo "📌 Run kubectl port-forward -n monitoring svc/prometheus-kube-prometheus-prometheus 9090:9090"
echo "📌 Run kubectl port-forward -n scaletest svc/scaletest-svc 8080:80"

#kubectl port-forward -n monitoring svc/prometheus-prometheus-oper-prometheus 9090:9090

helm install prometheus-adapter prometheus-community/prometheus-adapter \
  --namespace monitoring \
  --create-namespace \
  -f manifests/prometheus-values.yaml

sleep 60
# ПРОВЕРКА
kubectl get pods -n monitoring

# ПРОВЕРИМ ЧТО МЕТРИКА ЗАРЕГАЛАСЬ
kubectl get --raw "/apis/custom.metrics.k8s.io/v1beta1"



# helm upgrade prometheus-adapter prometheus-community/prometheus-adapter \
#   --namespace monitoring \
#   -f manifests/prometheus-values.yaml