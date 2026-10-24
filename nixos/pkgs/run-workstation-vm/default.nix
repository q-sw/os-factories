{ pkgs, qemu, OVMF, diskoImages }:

pkgs.writeShellScriptBin "run-workstation-vm" ''
  set -euo pipefail

  IMAGE_DIR="${diskoImages}"
  LOCAL_IMAGE="./workstation-sre.raw"

  # Rechercher le fichier image généré dans IMAGE_DIR
  SOURCE_IMAGE=""
  for f in "$IMAGE_DIR"/*; do
    if [ -f "$f" ]; then
      SOURCE_IMAGE="$f"
      break
    fi
  done

  if [ -z "$SOURCE_IMAGE" ]; then
    echo "Erreur : Aucune image disque trouvee dans $IMAGE_DIR" >&2
    exit 1
  fi

  if [ ! -f "$LOCAL_IMAGE" ]; then
    echo "=========================================================="
    echo "Création de la copie de travail locale de l'image raw..."
    echo "=========================================================="
    # Créer un fichier sparse instantané pour économiser l'espace disque
    cp --sparse=always "$SOURCE_IMAGE" "$LOCAL_IMAGE"
    chmod 644 "$LOCAL_IMAGE"
  fi

  echo "=========================================================="
  echo "Démarrage de la VM QEMU/KVM réelle (Layout LUKS + Disko)"
  echo "Appuyez sur Ctrl+C pour arrêter."
  echo "=========================================================="

  # Lancer QEMU sur notre image de travail brute avec le firmware UEFI (OVMF)
  ${qemu}/bin/qemu-system-x86_64 \
    -enable-kvm \
    -cpu host \
    -smp 4 \
    -m 8192 \
    -bios ${OVMF.fd}/FV/OVMF.fd \
    -drive file="$LOCAL_IMAGE",format=raw,media=disk,if=virtio \
    -net nic,model=virtio \
    -net user,hostfwd=tcp::2222-:22 \
    -device virtio-keyboard \
    -vga virtio \
    -display gtk,gl=on || {
      # Fallback si gtk/gl ne fonctionne pas (ex: en mode sans affichage hôte)
      echo "Affichage GTK/GL indisponible. Bascule sur la console TTY..."
      ${qemu}/bin/qemu-system-x86_64 \
        -enable-kvm \
        -cpu host \
        -smp 4 \
        -m 4096 \
        -bios ${OVMF.fd}/FV/OVMF.fd \
        -drive file="$LOCAL_IMAGE",format=raw,media=disk,if=virtio \
        -net nic,model=virtio \
        -net user,hostfwd=tcp::2222-:22 \
        -device virtio-keyboard \
        -vga virtio \
        -nographic
    }
''
