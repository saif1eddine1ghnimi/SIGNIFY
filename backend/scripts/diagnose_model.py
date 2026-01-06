import tensorflow as tf
import numpy as np
import os
import cv2
import mediapipe as mp
from pathlib import Path

print("🔍 DIAGNOSTIC COMPLET DU SYSTÈME")
print("=" * 70)

# ============================================================================
# 1. VÉRIFIER LE DATASET
# ============================================================================
print("\n📁 1. VÉRIFICATION DU DATASET")
print("-" * 70)

dataset_path = "../dataset"
if not os.path.exists(dataset_path):
    print(f"❌ Dataset non trouvé: {dataset_path}")
else:
    classes = sorted([d for d in os.listdir(dataset_path) 
                     if os.path.isdir(os.path.join(dataset_path, d)) 
                     and len(d) == 1 and d.isalpha()])
    
    print(f"✅ Classes trouvées: {len(classes)}")
    total_images = 0
    for cls in classes:
        cls_path = os.path.join(dataset_path, cls)
        images = [f for f in os.listdir(cls_path) 
                 if f.lower().endswith(('.png', '.jpg', '.jpeg'))]
        total_images += len(images)
        status = "✅" if len(images) >= 50 else "⚠️"
        print(f"   {status} {cls}: {len(images)} images")
    
    print(f"\n   Total: {total_images} images")
    if total_images < len(classes) * 50:
        print(f"   ⚠️  Recommandation: minimum {len(classes) * 50} images (50 par classe)")

# ============================================================================
# 2. TESTER L'EXTRACTION DE LANDMARKS
# ============================================================================
print("\n\n🔬 2. TEST D'EXTRACTION DE LANDMARKS")
print("-" * 70)

mp_hands = mp.solutions.hands

def extract_landmarks(image_path):
    """Extraire landmarks exactement comme dans train_model.py"""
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

# Tester sur quelques images
test_images = []
for cls in classes[:3]:  # Tester 3 classes
    cls_path = os.path.join(dataset_path, cls)
    images = [f for f in os.listdir(cls_path) if f.lower().endswith(('.jpg', '.png'))]
    if images:
        test_images.append((cls, os.path.join(cls_path, images[0])))

print("Test sur quelques images:")
landmark_stats = []
for cls, img_path in test_images:
    landmarks = extract_landmarks(img_path)
    if landmarks is not None:
        landmark_stats.append(landmarks)
        print(f"   ✅ {cls}: {len(landmarks)} valeurs")
        print(f"      Range: [{landmarks.min():.3f}, {landmarks.max():.3f}]")
    else:
        print(f"   ❌ {cls}: Échec extraction")

if landmark_stats:
    all_landmarks = np.concatenate(landmark_stats)
    print(f"\n📊 Statistiques globales des landmarks:")
    print(f"   Min: {all_landmarks.min():.4f}")
    print(f"   Max: {all_landmarks.max():.4f}")
    print(f"   Moyenne: {all_landmarks.mean():.4f}")
    print(f"   Écart-type: {all_landmarks.std():.4f}")

# ============================================================================
# 3. VÉRIFIER LE MODÈLE H5
# ============================================================================
print("\n\n🧠 3. VÉRIFICATION DU MODÈLE H5")
print("-" * 70)

model_h5_path = "../models/model.h5"
if os.path.exists(model_h5_path):
    try:
        model = tf.keras.models.load_model(model_h5_path)
        print(f"✅ Modèle H5 chargé")
        print(f"\nArchitecture:")
        model.summary()
        
        # Test avec landmarks réels
        if landmark_stats:
            test_input = landmark_stats[0].reshape(1, -1)
            prediction = model.predict(test_input, verbose=0)
            predicted_idx = np.argmax(prediction[0])
            confidence = prediction[0][predicted_idx]
            
            print(f"\n🧪 Test avec un vrai landmark:")
            print(f"   Prédiction: Classe {predicted_idx}")
            print(f"   Confiance: {confidence:.2%}")
            print(f"   Top 3: {np.argsort(prediction[0])[-3:][::-1]}")
            
    except Exception as e:
        print(f"❌ Erreur chargement H5: {e}")
else:
    print(f"❌ Modèle H5 non trouvé: {model_h5_path}")

# ============================================================================
# 4. VÉRIFIER LE MODÈLE TFLITE
# ============================================================================
print("\n\n⚡ 4. VÉRIFICATION DU MODÈLE TFLITE")
print("-" * 70)

tflite_path = "../models/model.tflite"
labels_path = "../models/labels.txt"

if os.path.exists(tflite_path):
    # Charger labels
    with open(labels_path, 'r', encoding='utf-8') as f:
        labels = [line.strip() for line in f if line.strip()]
    
    print(f"✅ Modèle TFLite chargé")
    print(f"✅ Labels: {len(labels)} classes")
    
    # Initialiser l'interpréteur
    interpreter = tf.lite.Interpreter(model_path=tflite_path)
    interpreter.allocate_tensors()
    
    input_details = interpreter.get_input_details()
    output_details = interpreter.get_output_details()
    
    print(f"\n📊 Détails:")
    print(f"   Input shape: {input_details[0]['shape']}")
    print(f"   Output shape: {output_details[0]['shape']}")
    print(f"   Input dtype: {input_details[0]['dtype']}")
    
    # Test avec des landmarks réels
    if landmark_stats:
        print(f"\n🧪 Test avec 5 landmarks réels:")
        predictions_count = {}
        
        for i, landmarks in enumerate(landmark_stats[:5]):
            test_input = landmarks.reshape(1, 63).astype(np.float32)
            interpreter.set_tensor(input_details[0]['index'], test_input)
            interpreter.invoke()
            output = interpreter.get_tensor(output_details[0]['index'])
            
            predicted_idx = np.argmax(output[0])
            confidence = output[0][predicted_idx]
            predicted_letter = labels[predicted_idx]
            
            predictions_count[predicted_letter] = predictions_count.get(predicted_letter, 0) + 1
            print(f"   Test {i+1}: {predicted_letter} ({confidence:.1%})")
        
        print(f"\n📊 Distribution:")
        for letter, count in predictions_count.items():
            print(f"   {letter}: {count}/5")
        
        if len(predictions_count) == 1:
            print(f"\n⚠️  PROBLÈME DÉTECTÉ: Le modèle prédit toujours '{list(predictions_count.keys())[0]}'")
            print(f"   Causes possibles:")
            print(f"   1. Pas assez de données d'entraînement")
            print(f"   2. Modèle sous-entraîné (pas assez d'epochs)")
            print(f"   3. Déséquilibre dans le dataset")
            print(f"   4. Problème dans l'architecture du modèle")
        else:
            print(f"\n✅ Le modèle semble fonctionnel")
    
else:
    print(f"❌ Modèle TFLite non trouvé: {tflite_path}")

# ============================================================================
# 5. RECOMMANDATIONS
# ============================================================================
print("\n\n💡 5. RECOMMANDATIONS")
print("-" * 70)

recommendations = []

if total_images < len(classes) * 50:
    recommendations.append("📸 Collectez plus d'images (minimum 50 par lettre)")

if len(predictions_count) == 1:
    recommendations.append("🔄 Ré-entraînez le modèle avec plus d'epochs (100 au lieu de 50)")
    recommendations.append("📊 Vérifiez l'équilibre du dataset")
    recommendations.append("🎯 Augmentez la complexité du modèle")

if not recommendations:
    recommendations.append("✅ Tout semble correct!")

for rec in recommendations:
    print(f"   {rec}")

print("\n" + "=" * 70)
print("✅ Diagnostic terminé!")