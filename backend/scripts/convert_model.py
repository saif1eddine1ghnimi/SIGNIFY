import tensorflow as tf
import os



def convert_landmarks_model():
    try:
        if not os.path.exists('../models/model.h5'):
            print("❌ model.h5 غير موجود")
            return
        
        model = tf.keras.models.load_model('../models/model.h5')
        
        # التحويل مع تحسينات
        converter = tf.lite.TFLiteConverter.from_keras_model(model)
        converter.optimizations = [tf.lite.Optimize.DEFAULT]
        
        tflite_model = converter.convert()
        
        with open('../models/model.tflite', 'wb') as f:
            f.write(tflite_model)
        
        file_size = os.path.getsize('../models/model.tflite') / 1024  # KB
        print(f"✅ تم التحويل: ../models/model.tflite ({file_size:.1f} KB)")
        print("   ⚡ نموذج صغير وسريع جداً!")
        
    except Exception as e:
        print(f"❌ خطأ: {e}")

if __name__ == "__main__":
    convert_landmarks_model()