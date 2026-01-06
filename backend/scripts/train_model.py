import tensorflow as tf
from tensorflow import keras
import numpy as np

print("🚀 بدء تحميل البيانات مع استخراج landmarks اليد...")

import tensorflow as tf
import numpy as np
import os
import cv2
from sklearn.model_selection import train_test_split
import matplotlib.pyplot as plt
import mediapipe as mp

mp_hands = mp.solutions.hands

dataset_path = "../dataset"
model_save_path = "../models/model.h5"

def extract_hand_landmarks(image_path):
    # Extrait 21 points landmarks de la main à partir d'une image. Retourne un array de 63 valeurs (21x3) ou None si aucune main détectée.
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

def load_dataset_with_landmarks():
    features = []
    labels = []
    class_names = []
    skipped_images = 0
    classes = sorted([d for d in os.listdir(dataset_path) if os.path.isdir(os.path.join(dataset_path, d))])
    classes = [c for c in classes if len(c) == 1 and c.isalpha()]
    print(f"📁 الحروف المكتشفة: {classes}")
    for class_index, class_name in enumerate(classes):
        class_names.append(class_name)
        class_path = os.path.join(dataset_path, class_name)
        image_files = [f for f in os.listdir(class_path) if f.lower().endswith(('.png', '.jpg', '.jpeg'))]
        print(f"   📂 {class_name}: {len(image_files)} صورة")
        class_processed = 0
        for img_file in image_files:
            img_path = os.path.join(class_path, img_file)
            try:
                landmarks = extract_hand_landmarks(img_path)
                if landmarks is not None and len(landmarks) == 63:
                    norm_landmarks = normalize_landmarks(landmarks)
                    features.append(norm_landmarks)
                    labels.append(class_index)
                    class_processed += 1
                else:
                    skipped_images += 1
            except Exception as e:
                print(f"      ❌ خطأ في {img_path}: {e}")
                skipped_images += 1
        print(f"      ✅ معالجة: {class_processed} | ❌ تخطي: {len(image_files) - class_processed}")
    print(f"\n📊 إحصائيات المعالجة:")
    print(f"   - الصور المعالجة بنجاح: {len(features)}")
    print(f"   - الصور المتخطاة: {skipped_images}")
    return np.array(features), np.array(labels), class_names

def create_landmarks_model(num_classes):
    # Nouveau modèle dense pour landmarks de la main
    model = tf.keras.Sequential([
        tf.keras.layers.Dense(256, activation='relu', input_shape=(63,)),
        tf.keras.layers.BatchNormalization(),
        tf.keras.layers.Dropout(0.4),
        tf.keras.layers.Dense(128, activation='relu'),
        tf.keras.layers.BatchNormalization(),
        tf.keras.layers.Dropout(0.3),
        tf.keras.layers.Dense(64, activation='relu'),
        tf.keras.layers.BatchNormalization(),
        tf.keras.layers.Dropout(0.2),
        tf.keras.layers.Dense(32, activation='relu'),
        tf.keras.layers.Dense(num_classes, activation='softmax')
    ])
    return model

print("🔄 جاري استخراج landmarks من الصور...")
X, y, class_names = load_dataset_with_landmarks()

if len(X) == 0:
    print("❌ لم يتم استخراج أي landmarks!")
    print("   ⚠️  تأكد من:")
    print("   1. الصور تحتوي على أيادي واضحة")
    print("   2. الإضاءة كافية")
    print("   3. اليد مرئية بالكامل")
    exit()

print(f"\n🎯 البيانات جاهزة للتدريب:")
print(f"   - عدد العينات: {len(X)}")
print(f"   - عدد الحروف: {len(class_names)}")
print(f"   - شكل البيانات: {X.shape}")

X_train, X_temp, y_train, y_temp = train_test_split(
    X, y, test_size=0.2, random_state=42, stratify=y
)
X_val, X_test, y_val, y_test = train_test_split(
    X_temp, y_temp, test_size=0.5, random_state=42, stratify=y_temp
)

print(f"\n✅ التقسيم:")
print(f"   - التدريب: {len(X_train)} عينة")
print(f"   - التحقق: {len(X_val)} عينة")
print(f"   - الاختبار: {len(X_test)} عينة")

model = create_landmarks_model(len(class_names))
model.compile(
    optimizer=tf.keras.optimizers.Adam(learning_rate=0.001),
    loss='sparse_categorical_crossentropy',
    metrics=['accuracy']
)

print(f"\n🧠 نموذج Landmarks:")
model.summary()

print("\n🎯 بدء التدريب على landmarks اليد...")
history = model.fit(
    X_train, y_train,
    epochs=50,
    validation_data=(X_val, y_val),
    batch_size=32,
    verbose=1,
    callbacks=[
        tf.keras.callbacks.EarlyStopping(patience=10, restore_best_weights=True),
        tf.keras.callbacks.ReduceLROnPlateau(factor=0.5, patience=5)
    ]
)

test_loss, test_accuracy = model.evaluate(X_test, y_test, verbose=0)
print(f"\n🎯 دقة النموذج على الاختبار: {test_accuracy:.2%}")

import time
start_time = time.time()
for i in range(100):
    model.predict(X_test[:1], verbose=0)
inference_time = (time.time() - start_time) / 100
print(f"⏱️  سرعة الاستدلال: {inference_time*1000:.1f} مللي ثانية")
print(f"   → {1/inference_time:.0f} تنبؤ/ثانية ← ⚡ سريع جداً!")

model.save(model_save_path)
with open("../models/class_names.txt", "w", encoding="utf-8") as f:
    for class_name in class_names:
        f.write(f"{class_name}\n")

print(f"\n💾 تم الحفظ:")
print(f"   - النموذج: {model_save_path}")
print(f"   : ../models/labels.txt")

plt.figure(figsize=(12, 4))
plt.subplot(1, 2, 1)
plt.plot(history.history['accuracy'], label='دقة التدريب')
plt.plot(history.history['val_accuracy'], label='دقة التحقق')
plt.title('دقة النموذج (Landmarks)')
plt.legend()
plt.subplot(1, 2, 2)
plt.plot(history.history['loss'], label='خسارة التدريب')
plt.plot(history.history['val_loss'], label='خسارة التحقق')
plt.title('خسارة النموذج (Landmarks)')
plt.legend()
plt.savefig('../models/training_landmarks.png')
print("📈 تم حفظ الرسم البياني")
print("\n🎉 تم الانتهاء! النموذج يتعرف على landmarks اليد بدقة عالية!")
print(f"   - شكل البيانات: {X.shape}")

X_train, X_temp, y_train, y_temp = train_test_split(
    X, y, test_size=0.2, random_state=42, stratify=y
)

X_val, X_test, y_val, y_test = train_test_split(
    X_temp, y_temp, test_size=0.5, random_state=42, stratify=y_temp
)

print(f"\n✅ التقسيم:")
print(f"   - التدريب: {len(X_train)} عينة")
print(f"   - التحقق: {len(X_val)} عينة")
print(f"   - الاختبار: {len(X_test)} عينة")

model = create_landmarks_model(len(class_names))

model.compile(
    optimizer=tf.keras.optimizers.Adam(learning_rate=0.001),
    loss='sparse_categorical_crossentropy',
    metrics=['accuracy']
)

print(f"\n🧠 نموذج Landmarks:")
model.summary()

print("\n🎯 بدء التدريب على landmarks اليد...")
history = model.fit(
    X_train, y_train,
    epochs=50,
    validation_data=(X_val, y_val),
    batch_size=32,
    verbose=1,
    callbacks=[
        tf.keras.callbacks.EarlyStopping(patience=10, restore_best_weights=True),
        tf.keras.callbacks.ReduceLROnPlateau(factor=0.5, patience=5)
    ]
)

test_loss, test_accuracy = model.evaluate(X_test, y_test, verbose=0)
print(f"\n🎯 دقة النموذج على الاختبار: {test_accuracy:.2%}")

import time
start_time = time.time()
for i in range(100):
    model.predict(X_test[:1], verbose=0)
inference_time = (time.time() - start_time) / 100

print(f"⏱️  سرعة الاستدلال: {inference_time*1000:.1f} مللي ثانية")
print(f"   → {1/inference_time:.0f} تنبؤ/ثانية ← ⚡ سريع جداً!")

model.save(model_save_path)
with open("../models/class_names.txt", "w", encoding="utf-8") as f:
    for class_name in class_names:
        f.write(f"{class_name}\n")

print(f"\n💾 تم الحفظ:")
print(f"   - النموذج: {model_save_path}")
print(f"   : ../models/labels.txt")

plt.figure(figsize=(12, 4))
plt.subplot(1, 2, 1)
plt.plot(history.history['accuracy'], label='دقة التدريب')
plt.plot(history.history['val_accuracy'], label='دقة التحقق')
plt.title('دقة النموذج (Landmarks)')
plt.legend()

plt.subplot(1, 2, 2)
plt.plot(history.history['loss'], label='خسارة التدريب')
plt.plot(history.history['val_loss'], label='خسارة التحقق')
plt.title('خسارة النموذج (Landmarks)')
plt.legend()

plt.savefig('../models/training_landmarks.png')
print("📈 تم حفظ الرسم البياني")

print("\n🎉 تم الانتهاء! النموذج يتعرف على landmarks اليد بدقة عالية!")


def create_landmarks_model(num_classes):
    # Nouveau modèle dense pour landmarks de la main
    model = tf.keras.Sequential([
        tf.keras.layers.Input(shape=(63,)),
        tf.keras.layers.Dense(256, activation='relu'),
        tf.keras.layers.BatchNormalization(),
        tf.keras.layers.Dropout(0.4),

        tf.keras.layers.Dense(128, activation='relu'),
        tf.keras.layers.BatchNormalization(),
        tf.keras.layers.Dropout(0.3),

        tf.keras.layers.Dense(64, activation='relu'),
        tf.keras.layers.BatchNormalization(),
        tf.keras.layers.Dropout(0.2),

        tf.keras.layers.Dense(32, activation='relu'),
        tf.keras.layers.Dense(num_classes, activation='softmax')
    ])
    return model


print("🔄 جاري استخراج landmarks من الصور...")
X, y, class_names = load_dataset_with_landmarks()

if len(X) == 0:
    print("❌ لم يتم استخراج أي landmarks!")
    print("   ⚠️  تأكد من:")
    print("   1. الصور تحتوي على أيادي واضحة")
    print("   2. الإضاءة كافية")
    print("   3. اليد مرئية بالكامل")
    exit()

test_loss, test_accuracy = model.evaluate(X_test, y_test, verbose=0)

print(f"⏱️  سرعة الاستدلال: {inference_time*1000:.1f} مللي ثانية")
print(f"   → {1/inference_time:.0f} تنبؤ/ثانية ← ⚡ سريع جداً!")


model.save(model_save_path)
with open("../models/class_names.txt", "w", encoding="utf-8") as f:
    for class_name in class_names:
        f.write(f"{class_name}\n")

print(f"\n💾 تم الحفظ:")
print(f"   - النموذج: {model_save_path}")
print(f"   : ../models/labels.txt")


plt.figure(figsize=(12, 4))
plt.subplot(1, 2, 1)
plt.plot(history.history['accuracy'], label='دقة التدريب')
plt.plot(history.history['val_accuracy'], label='دقة التحقق')
plt.title('دقة النموذج (Landmarks)')
plt.legend()

plt.subplot(1, 2, 2)
plt.plot(history.history['loss'], label='خسارة التدريب')
plt.plot(history.history['val_loss'], label='خسارة التحقق')
plt.title('خسارة النموذج (Landmarks)')
plt.legend()

plt.savefig('../models/training_landmarks.png')
print("📈 تم حفظ الرسم البياني")

print("\n🎉 تم الانتهاء! النموذج يتعرف على landmarks اليد بدقة عالية!")