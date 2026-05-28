import cv2
import numpy as np
import joblib
from keras_facenet import FaceNet
from mtcnn import MTCNN
import requests
from io import BytesIO
from PIL import Image

from flask import Flask, request, jsonify
from flask_cors import CORS
from flask_mail import Mail, Message
import random

app = Flask(__name__)
CORS(app, resources={
    r"/*": {
        "origins": ["http://localhost:*"],
        "methods": ["OPTIONS", "POST"],
        "allow_headers": ["Content-Type"]
    }
})
# === Configure Flask-Mail ===
app.config.update(
    MAIL_SERVER='smtp.gmail.com',
    MAIL_PORT=587,
    MAIL_USE_TLS=True,
    MAIL_USERNAME='jayeshbhoge3@gmail.com', # enter your Gmail here
    MAIL_PASSWORD='njmn gopq cojt mijd', # enter App Password here
    MAIL_DEFAULT_SENDER='youremail@gmail.com'
)
mail = Mail(app)

svm_classifier, label_encoder = joblib.load("C://final project//backend//SafeChild-Missing-Child-Identification-System-Using-Deep-Learning-And-Multiclass-SVM-api//svm_facenet_97_45.pkl")
if hasattr(svm_classifier, 'predict_proba'):
    print("Probability estimates are enabled.")
else:
    print("This model does not support probability estimates. Consider retraining with probability=True.")


facenet_model = FaceNet()
mtcnn_detector = MTCNN()

def extract_facenet_embedding(image):
    image = cv2.resize(image, (160, 160))
    image = np.expand_dims(image, axis=0)
    embedding = facenet_model.embeddings(image)
    return embedding.flatten()

def fetch_image_from_url(url):
    response = requests.get(url)
    img = Image.open(BytesIO(response.content))
    return cv2.cvtColor(np.array(img), cv2.COLOR_RGB2BGR)

def extract_face_from_image(image):
    faces = mtcnn_detector.detect_faces(image)
    if not faces:
        return None
    x, y, width, height = faces[0]['box']
    face = image[y:y+height, x:x+width]
    return face

def predict_image(image_url):
    image = fetch_image_from_url(image_url)
    face = extract_face_from_image(image)
    if face is None:
        return ""
    feature_vector = extract_facenet_embedding(face)
    # predicted_label = svm_classifier.predict([feature_vector])[0]
    # class_name = label_encoder.inverse_transform([predicted_label])[0]
    # print(f"Predicted Class: {class_name}")
    # return class_name

    probabilities = svm_classifier.predict_proba([feature_vector])[0]
    print(f"Probabilities: {probabilities}")
    max_prob = np.max(probabilities)
    predicted_label = np.argmax(probabilities)
    if max_prob < 0.8:
        print("No match found.")
        return ""
    else:
        class_name = label_encoder.inverse_transform([predicted_label])[0]
        print(f"Predicted Class: {class_name}")
        return class_name


@app.route('/find', methods=['POST', 'OPTIONS'])
def find_child():
    if request.method == "OPTIONS":
        return jsonify({"status": "ok"}), 200
        
    data = request.json
    image_url = data.get('childImg')
    if not image_url:
        return jsonify({"childId": ""}), 400
    predicted_class = predict_image(image_url)
    return jsonify({"childId": predicted_class})

@app.route('/send_otp', methods=['POST'])
def send_otp():
    data = request.get_json()
    email = data.get('email')
    if not email:
        return jsonify({ 'success': False, 'error': 'Email required' }), 400

    # 1) generate OTP
    otp = random.randint(100000, 999999)

    # 2) send mail
    msg = Message(
        subject='Your OTP Code',
        sender=app.config['MAIL_USERNAME'],
        recipients=[email],
        body=f'Your OTP code is: {otp}'
    )
    try:
        mail.send(msg)
    except Exception as e:
        print("Error", e)
        return jsonify({ 'success': False, 'error': str(e) }), 500

    # 3) return JSON
    return jsonify({ 'success': True, 'otp': otp })

if __name__ == '__main__':
    app.run(port=5000)
