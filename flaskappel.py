from flask import Flask, request, jsonify
import cv2
import numpy as np
from ultralytics import YOLO
from flask_cors import CORS


app = Flask(__name__)
CORS(app) 
model = YOLO("yolov8n.pt")  # Charger le modèle YOLOv8

@app.route('/detect', methods=['POST'])
def detect_objects():
    if 'image' not in request.files:
        return jsonify({"error": "Aucune image reçue"}), 400
    
    # Lire l'image envoyée depuis Flutter
    file = request.files['image']
    img = cv2.imdecode(np.frombuffer(file.read(), np.uint8), cv2.IMREAD_COLOR)

    # Faire la détection avec YOLO
    results = model(img)

    # Stocker les objets détectés
    detections = []
    for result in results:
        for box in result.boxes:
            x1, y1, x2, y2 = map(int, box.xyxy[0])
            conf = float(box.conf[0])
            class_name = model.names[int(box.cls[0])]

            detections.append({
                "class": class_name,
                "confidence": conf,
                "box": [x1, y1, x2, y2]
            })

    return jsonify({"detections": detections})

if __name__ == '__main__':
    app.run(host="0.0.0.0", port=5000, debug=True)