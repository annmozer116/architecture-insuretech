
# Запускаем Nginx с нашей конфигурацией
docker run -d --name nginx-test \
  -p 8080:80 \
  -v $(pwd)/nginx.conf:/etc/nginx/nginx.conf:ro \
  nginx:alpine


docker exec nginx-test nginx -s reload