import json
import os

from dotenv import load_dotenv
from flask import Flask, jsonify, request
from pymongo import MongoClient

# Read MONGO_URI and DB_NAME from the .env file (or from the environment)
load_dotenv()

app = Flask(__name__)
app.json.sort_keys = False

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
DATA_FILE = os.path.join(BASE_DIR, "data.json")

MONGO_URI = os.getenv("MONGO_URI")
DB_NAME = os.getenv("DB_NAME", "flask_assignment")

_client = None


def get_collection():
    """Return the 'submissions' collection from MongoDB Atlas."""
    global _client
    if not MONGO_URI:
        raise RuntimeError("MONGO_URI is not set")
    if _client is None:
        _client = MongoClient(MONGO_URI, serverSelectionTimeoutMS=5000)
    return _client[DB_NAME]["submissions"]


@app.route("/")
def home():
    return jsonify({"service": "flask-backend", "status": "running"})


@app.route("/api")
def api():
    # Data is stored in data.json on the backend
    with open(DATA_FILE, "r") as file:
        data = json.load(file)
    return jsonify(data)


@app.route("/submit", methods=["POST"])
def submit():
    # Accept normal form data (from the Express frontend) or JSON
    payload = request.form if request.form else (request.get_json(silent=True) or {})
    name = str(payload.get("name", "")).strip()
    email = str(payload.get("email", "")).strip()

    if not name or not email:
        return jsonify({"status": "error", "message": "Name and email are required"}), 400

    try:
        get_collection().insert_one({"name": name, "email": email})
    except Exception as e:
        return jsonify({"status": "error", "message": f"Database error: {e}"}), 500

    return jsonify({"status": "success", "message": "Data submitted successfully"}), 201


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.getenv("PORT", 5000)))
