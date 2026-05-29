"""
Flask ML inference server for GrainVision backend integration.

Usage:
  python predict_server.py
  POST /predict with multipart image field "image"
"""
import tempfile
from pathlib import Path

from flask import Flask, jsonify, request
from flask_cors import CORS

from predict import predict

app = Flask(__name__)
CORS(app)


@app.route("/health", methods=["GET"])
def health():
    return jsonify({"status": "ok", "service": "GrainVision ML"})


@app.route("/predict", methods=["POST"])
def predict_endpoint():
    if "image" not in request.files:
        return jsonify({"error": "No image field"}), 400

    file = request.files["image"]
    suffix = Path(file.filename or "img.jpg").suffix or ".jpg"

    with tempfile.NamedTemporaryFile(suffix=suffix, delete=False) as tmp:
        file.save(tmp.name)
        try:
            result = predict(tmp.name)
            return jsonify(result)
        except Exception as e:
            return jsonify({"error": str(e)}), 500
        finally:
            Path(tmp.name).unlink(missing_ok=True)


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)
