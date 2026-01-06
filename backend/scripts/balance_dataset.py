import os
import random
import shutil

DATASET_DIR = os.path.join(os.path.dirname(__file__), '../dataset')
BACKUP_DIR = os.path.join(os.path.dirname(__file__), '../dataset_backup')

os.makedirs(BACKUP_DIR, exist_ok=True)

# Compter le nombre d'images par lettre
dirs = [d for d in os.listdir(DATASET_DIR) if os.path.isdir(os.path.join(DATASET_DIR, d))]
counts = {d: len([f for f in os.listdir(os.path.join(DATASET_DIR, d)) if os.path.isfile(os.path.join(DATASET_DIR, d, f))]) for d in dirs}

min_count = min(counts.values())
print(f"Réduction de chaque classe à {min_count} images.")

for letter in dirs:
    letter_dir = os.path.join(DATASET_DIR, letter)
    files = [f for f in os.listdir(letter_dir) if os.path.isfile(os.path.join(letter_dir, f))]
    if len(files) > min_count:
        to_remove = random.sample(files, len(files) - min_count)
        backup_letter_dir = os.path.join(BACKUP_DIR, letter)
        os.makedirs(backup_letter_dir, exist_ok=True)
        for f in to_remove:
            src = os.path.join(letter_dir, f)
            dst = os.path.join(backup_letter_dir, f)
            shutil.move(src, dst)
        print(f"{letter}: {len(to_remove)} images déplacées dans {backup_letter_dir}")
    else:
        print(f"{letter}: OK ({len(files)} images)")

print("Équilibrage terminé. Les images retirées sont sauvegardées dans dataset_backup/.")
