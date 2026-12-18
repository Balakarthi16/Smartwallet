from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    mysql_url: str = "mysql+pymysql://root:password@localhost:3306/smartwallet"
    firebase_credentials_path: str = "./firebase-adminsdk.json"
    ai_api_key: str = ""
    ai_model: str = "gemini-2.5-flash"
    razorpay_key_id: str = ""
    razorpay_key_secret: str = ""
    razorpay_webhook_secret: str = ""
    cors_origins: str = "*"
    environment: str = "development"

    class Config:
        env_file = ".env"
        extra = "ignore"


settings = Settings()
