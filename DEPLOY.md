# 魅 App 部署文档

## 快速开始

### 方式一：Docker Compose（推荐）

```bash
git clone <repository>
cd ccw

# 启动后端 + PostgreSQL
cd backend
cp .env.example .env
docker-compose up -d

# 等待数据库启动后，启动前端
cd ../frontend
cp .env.example .env
flutter pub get
flutter run
```

访问：
- 后端 API: http://localhost:8000
- API 文档: http://localhost:8000/docs
- 前端: `flutter run` 后在模拟器/浏览器打开

---

## 后端部署

### 环境要求
- Python 3.11+
- PostgreSQL 15+

### 本地运行

```bash
cd backend

# 安装依赖
pip install -r requirements.txt

# 创建 .env
cp .env.example .env
# 编辑 .env 配置数据库连接

# 运行
uvicorn app.main:app --reload
```

### Docker 部署

```bash
cd backend
docker-compose up -d
```

### 生产部署

```bash
# 使用 Gunicorn
pip install gunicorn
gunicorn app.main:app -w 4 -k uvicorn.workers.UvicornWorker -b 0.0.0.0:8000
```

---

## 前端部署

### 环境要求
- Flutter 3.2.0+
- Dart 3.2.0+

### 运行

```bash
cd frontend

# 安装依赖
flutter pub get

# 运行
flutter run

# Web 构建
flutter build web
```

### 环境变量

创建 `.env` 文件：
```
API_BASE_URL=http://your-api-url
```

---

## 服务器部署（生产环境）

### 后端

```bash
# 使用 systemd 管理
sudo cp mei-backend.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable mei-backend
sudo systemctl start mei-backend
```

### 前端 Web

```bash
cd frontend
flutter build web

# 使用 Nginx 托管
sudo cp -r build/* /var/www/mei-app/
```

Nginx 配置：
```nginx
server {
    listen 80;
    server_name your-domain.com;
    root /var/www/mei-app;

    location / {
        try_files $uri $uri/ /index.html;
    }

    location /api/ {
        proxy_pass http://localhost:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

---

## 健康检查

- 后端: `curl http://localhost:8000/health` → `{"status":"healthy"}`
- API 文档: http://localhost:8000/docs

---

## 故障排查

### 数据库连接失败
检查 `backend/.env` 中的 `POSTGRES_HOST` 是否为 `localhost`

### 前端无法连接 API
检查 `frontend/.env` 中的 `API_BASE_URL` 是否正确

### Flutter 编译失败
运行 `flutter clean && flutter pub get`
