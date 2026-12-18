# SmartWallet Production Deployment Guide

## 1. Prerequisites
- **Python 3.11+** & **MySQL 8.0+**
- **Flutter 3.13+**
- **Firebase Project** (Auth, Cloud Firestore, Cloud Messaging, Admin SDK JSON)
- **Razorpay Account** (Sandbox/Test keys first, then Live keys after KYC)

## 2. Backend Setup (FastAPI + MySQL)
```bash
cd backend
python -m venv venv
source venv/bin/activate  # or .\venv\Scripts\activate on Windows
pip install -r requirements.txt
cp .env.example .env
```
Configure `.env` with `MYSQL_URL`, `FIREBASE_CREDENTIALS_PATH`, `AI_API_KEY`, and `RAZORPAY_*` keys.
Run behind HTTPS/TLS (e.g. Nginx/Caddy reverse proxy + Gunicorn/Uvicorn):
```bash
uvicorn app.main:app --host 0.0.0.0 --port 8000
```

## 3. Database Backup Strategy
Schedule daily automated `mysqldump` backups with 30-day retention:
```bash
mysqldump -u root -p smartwallet > backup_$(date +%F).sql
```

## 4. Flutter Production Build
```bash
flutter pub get
flutter test
flutter build apk --release --dart-define=API_BASE_URL=https://api.yourdomain.com/api/v1
```
