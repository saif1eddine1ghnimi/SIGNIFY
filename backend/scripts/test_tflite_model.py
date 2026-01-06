import numpy as np
import cv2
import tensorflow as tf
import mediapipe as mp
import os

# Chemins
MODEL_PATH = '../models/model.tflite'
LABELS_PATH = '../models/labels.txt'
DATASET_PATH = '../dataset'

# Chargement des labels
with open(LABELS_PATH, 'r', encoding='utf-8') as f:
    class_names = [line.strip() for line in f.readlines()]

# Chargement du modèle TFLite
tflite_interpreter = tf.lite.Interpreter(model_path=MODEL_PATH)
tflite_interpreter.allocate_tensors()
input_details = tflite_interpreter.get_input_details()
output_details = tflite_interpreter.get_output_details()

mp_hands = mp.solutions.hands

def extract_hand_landmarks(image_path):
    with mp_hands.Hands(
        static_image_mode=True,
        max_num_hands=1,
        min_detection_confidence=0.5
    ) as hands:
        image = cv2.imread(image_path)
        if image is None:
            return None
        image_rgb = cv2.cvtColor(image, cv2.COLOR_BGR2RGB)
        results = hands.process(image_rgb)
        if results.multi_hand_landmarks:
            landmarks = []
            for hand_landmarks in results.multi_hand_landmarks:
                for landmark in hand_landmarks.landmark:
                    landmarks.extend([landmark.x, landmark.y, landmark.z])
            return np.array(landmarks)
    return None

def normalize_landmarks(landmarks):
    landmarks = np.array(landmarks).reshape((21, 3))
    wrist = landmarks[0]
    rel_landmarks = landmarks - wrist
    dists = np.linalg.norm(rel_landmarks, axis=1)
    max_dist = np.max(dists[1:])
    if max_dist < 1e-6:
        max_dist = 1.0
    norm_landmarks = rel_landmarks / max_dist
    return norm_landmarks.flatten()

def predict_tflite(norm_landmarks):
    input_data = np.expand_dims(norm_landmarks.astype(np.float32), axis=0)
    tflite_interpreter.set_tensor(input_details[0]['index'], input_data)
    tflite_interpreter.invoke()
    output_data = tflite_interpreter.get_tensor(output_details[0]['index'])
    return output_data[0]

def test_on_sample_images(n_per_class=2):
    print('--- Test du modèle TFLite sur quelques images ---')
    for class_name in class_names:
        class_dir = os.path.join(DATASET_PATH, class_name)
        if not os.path.isdir(class_dir):
            continue
        images = [f for f in os.listdir(class_dir) if f.lower().endswith(('.png', '.jpg', '.jpeg'))]
        for img_file in images[:n_per_class]:
            img_path = os.path.join(class_dir, img_file)
            landmarks = extract_hand_landmarks(img_path)
            if landmarks is not None and len(landmarks) == 63:
                norm_landmarks = normalize_landmarks(landmarks)
                probs = predict_tflite(norm_landmarks)
                top5_idx = np.argsort(probs)[::-1][:5]
                print(f'Image: {img_path}')
                print('  Top-5 prédictions:')
                for rank, idx in enumerate(top5_idx):
                    print(f'    {rank+1}. {class_names[idx]} ({probs[idx]*100:.1f}%)')
                print(f'  Vraie classe: {class_name}\n')
            else:
                print(f'Image: {img_path} -- landmarks non détectés')

if __name__ == '__main__':
    test_on_sample_images(n_per_class=2)
