import logging
from pymongo import MongoClient
from pymongo.errors import ConnectionFailure, ServerSelectionTimeoutError

logger = logging.getLogger("greenguardian")

class Database:
    """MongoDB Client Wrapper & Connection Lifecycle Manager."""

    def __init__(self):
        self.client = None
        self.db = None

    def init_app(self, app):
        mongo_uri = app.config.get("MONGO_URI", "mongodb://localhost:27017/greenguardian_db")
        try:
            # Short serverSelectionTimeoutMS so app doesn't hang if Mongo is offline
            self.client = MongoClient(mongo_uri, serverSelectionTimeoutMS=2000)
            db_name = mongo_uri.split("/")[-1].split("?")[0] or "greenguardian_db"
            self.db = self.client[db_name]
            logger.info("MongoDB client initialized for database: %s", db_name)
        except Exception as e:
            logger.error("Failed to initialize MongoDB client: %s", str(e))
            self.client = None
            self.db = None

    def check_connection(self):
        """Pings MongoDB and returns status dict."""
        if not self.client:
            return {
                "connected": False,
                "status": "offline",
                "message": "MongoDB client is not initialized"
            }
        try:
            # Issue a admin command ping to check connectivity
            self.client.admin.command('ping')
            return {
                "connected": True,
                "status": "connected",
                "message": "MongoDB connection active"
            }
        except (ConnectionFailure, ServerSelectionTimeoutError) as e:
            logger.warning("MongoDB ping failed: %s", str(e))
            return {
                "connected": False,
                "status": "disconnected",
                "message": "Unable to connect to MongoDB server at configured URI"
            }
        except Exception as e:
            logger.error("Unexpected MongoDB connection error: %s", str(e))
            return {
                "connected": False,
                "status": "error",
                "message": str(e)
            }

    def close(self):
        if self.client:
            self.client.close()
            logger.info("MongoDB client closed")

# Global DB Instance
db = Database()
