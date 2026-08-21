import os

DATABASE_URL = os.environ.get("DATABASE_URL", "postgresql://karaoke:karaoke_dev@db:5432/karaoke")
