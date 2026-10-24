#!/usr/bin/env bash
set -euo pipefail

# S'assurer d'être exécuté en tant que root
if [ "$EUID" -ne 0 ]; then
  echo "Erreur: Ce script doit être exécuté avec sudo (sudo sre-personalize-luks)" >&2
  exit 1
fi

echo "=========================================================="
echo "   Personnalisation du chiffrement de disque LUKS"
echo "=========================================================="
echo ""

# 1. Détecter le périphérique LUKS actif
if ! cryptsetup status crypted >/dev/null 2>&1; then
  echo "Erreur: Le conteneur LUKS 'crypted' n'est pas actif." >&2
  exit 1
fi

device=$(cryptsetup status crypted | grep "device:" | awk '{print $2}')
echo "Périphérique LUKS détecté : $device"
echo ""

# 2. Lancer le processus interactif de changement de clé
echo "Modification de la clé de déchiffrement du disque..."
echo "Vous devez saisir le mot de passe actuel (par défaut : 'sre') puis votre nouveau mot de passe."
echo ""

if cryptsetup luksChangeKey "$device"; then
  echo ""
  echo "✅ Clé de chiffrement mise à jour avec succès !"

  # 3. Mettre à jour l'état de premier boot
  rm -f /var/lib/sre-luks-setup-pending
  touch /var/lib/sre-luks-setup-completed
  echo "Fichier de configuration de premier boot nettoyé."
else
  echo ""
  echo "❌ Échec de la modification de la clé LUKS." >&2
  exit 1
fi
