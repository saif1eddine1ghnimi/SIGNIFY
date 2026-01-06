# SIGNIFY

## Présentation du projet

SIGNIFY est une application mobile développée avec Flutter, permettant la reconnaissance en temps réel de la langue des signes (alphabet) grâce à l’intelligence artificielle. L’application utilise la caméra du smartphone pour détecter les gestes de la main, les interpréter via un modèle IA embarqué (TensorFlow Lite), et restituer la lettre reconnue à l’utilisateur, à l’écrit et à l’oral. Un historique des traductions est également disponible.

---

## Equipe du projet 

Saif Eddine Ghnimi , élève ingénieur à Sup'Com - Tunisie 

## Comment exécuter le frontend (application mobile Flutter)

### Prérequis
- Flutter SDK (https://flutter.dev/docs/get-started/install)
- Un appareil Android/iOS ou un émulateur
- Android Studio ou VS Code recommandé

### Installation

1. Activer la mode développeur sur votre smartphone puis activer usb debugging et lier votre smartphone à votre pc par un cable USB performant 
   
2. Naviguer vers le dossier fronend à partie du terminal :
   ```
   cd signify_project/frontend
   ```
3. Installez les dépendances :
   ```
   flutter pub get
   ```
4. Lancez l’application sur un appareil ou un émulateur :
   ```
   flutter run
   ```

---

## Comment exécuter le backend (scripts Python)

### Prérequis
- Python 3.8+
- pip

### Installation
1. Accédez au dossier backend :
   ```
   cd ../backend/scripts
   ```
2. Installez les dépendances :
   ```
   pip install -r requirements.txt
   ```
3. Utilisez les scripts selon vos besoins :
   - Entraînement du modèle :
     ```
     python train_model.py
     ```
   - Conversion du modèle :
     ```
     python convert_model.py
     ```
   - Analyse ou diagnostic :
     ```
     python analyze_dataset.py
     python diagnose_model.py
     ```
   - Équilibrage du dataset :
     ```
     python balance_dataset.py
     ```

> Le backend sert principalement à l’entraînement et à la gestion du modèle IA. L’application mobile fonctionne ensuite de façon autonome avec le modèle embarqué.

---

## Structure du projet

- `frontend/` : Application mobile Flutter (code source, assets, modèles)
- `backend/` : Scripts Python pour l’IA, le traitement et la gestion des données

