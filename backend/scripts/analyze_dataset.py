import os
from collections import defaultdict

DATASET_DIR = os.path.join(os.path.dirname(__file__), '../dataset')

counts = defaultdict(int)

for letter in sorted(os.listdir(DATASET_DIR)):
    letter_dir = os.path.join(DATASET_DIR, letter)
    if os.path.isdir(letter_dir):
        num_files = len([f for f in os.listdir(letter_dir) if os.path.isfile(os.path.join(letter_dir, f))])
        counts[letter] = num_files

print("Nombre d'images par lettre :")
for letter, count in counts.items():
    print(f"{letter}: {count}")

max_letter = max(counts, key=counts.get)
min_letter = min(counts, key=counts.get)
print(f"\nLettre la plus représentée : {max_letter} ({counts[max_letter]})")
print(f"Lettre la moins représentée : {min_letter} ({counts[min_letter]})")
