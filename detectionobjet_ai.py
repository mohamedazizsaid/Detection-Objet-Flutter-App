import cv2
from ultralytics import YOLO

# Charger le modèle YOLOv8 pré-entraîné (automatiquement téléchargé)
model = YOLO("yolov8n.pt")

# Ouvrir la caméra
cap = cv2.VideoCapture(0)

while cap.isOpened():
    ret, frame = cap.read()
    if not ret:
        break

    # Faire la détection avec YOLO
    results = model(frame)

    # Dessiner les détections
    for result in results:
        for box in result.boxes:
            x1, y1, x2, y2 = map(int, box.xyxy[0])  # Coordonées de la boîte
            conf = box.conf[0].item()  # Confiance
            label = f"{model.names[int(box.cls[0])]}: {conf:.2f}"

            # Dessiner le rectangle et le texte
            cv2.rectangle(frame, (x1, y1), (x2, y2), (0, 255, 0), 2)
            cv2.putText(frame, label, (x1, y1 - 10), cv2.FONT_HERSHEY_SIMPLEX, 0.5, (0, 255, 0), 2)

    # Affichage
    cv2.imshow("YOLOv8 - Détection d'objets", frame)

    if cv2.waitKey(1) & 0xFF == ord('q'):
        break

cap.release()
cv2.destroyAllWindows()
