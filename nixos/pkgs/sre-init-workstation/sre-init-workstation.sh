#!/usr/bin/env bash
set -euo pipefail

echo "=========================================================="
echo "   Initialisation de la Station de Travail SRE"
echo "=========================================================="
echo ""

SSH_DIR="$HOME/.ssh"
SECRETS_DIR="$HOME/.secrets"
WORKSPACE_DIR="$HOME/workspaces/client-a"

echo "Souhaitez-vous :"
echo "  1) Configurer une NOUVELLE identité (Générer clé SSH & clés VPN Wireguard)"
echo "  2) Importer des clés existantes (Afficher la procédure de migration)"
read -rp "Votre choix (1 ou 2) : " choice

if [ "$choice" = "1" ]; then
  echo ""
  echo "--- 🟢 Génération d'une nouvelle identité SRE ---"
  echo ""

  # 1. Génération de la clé SSH sur l'hôte (sans sudo)
  mkdir -p "$SSH_DIR"
  chmod 700 "$SSH_DIR"
  if [ -f "$SSH_DIR/id_ed25519" ]; then
    echo "⚠️ Une clé SSH existe déjà sous $SSH_DIR/id_ed25519."
    read -rp "Voulez-vous la remplacer ? (o/N) : " replace
    if [[ "$replace" =~ ^[oO]$ ]]; then
      rm -f "$SSH_DIR/id_ed25519" "$SSH_DIR/id_ed25519.pub"
      ssh-keygen -t ed25519 -f "$SSH_DIR/id_ed25519" -N "" -C "sre-workstation"
      echo "✅ Nouvelle clé SSH générée avec succès."
    else
      echo "Conservation de la clé SSH existante."
    fi
  else
    ssh-keygen -t ed25519 -f "$SSH_DIR/id_ed25519" -N "" -C "sre-workstation"
    echo "✅ Nouvelle clé SSH générée."
  fi

  # 2. Génération de la clé Wireguard sur l'hôte (sans sudo)
  mkdir -p "$SECRETS_DIR"
  chmod 700 "$SECRETS_DIR"

  # Génération de la clé privée de test pour Client A
  wg_key=$(wg genkey)
  wg_pub=$(echo "$wg_key" | wg pubkey)
  echo "$wg_key" > "$SECRETS_DIR/wireguard_client_a_private_key"
  chmod 600 "$SECRETS_DIR/wireguard_client_a_private_key"
  echo "✅ Clé privée VPN Wireguard Client A générée localement sous $SECRETS_DIR/wireguard_client_a_private_key"

  # 3. Récapitulatif à transmettre
  echo ""
  echo "=========================================================="
  echo "📄 INFORMATIONS DE SÉCURITÉ À TRANSMETTRE À VOTRE SRE/ADMIN"
  echo "=========================================================="
  echo ""
  echo "1. Clé publique SSH (à renseigner dans GitHub/GitLab ou chez vos clients) :"
  cat "$SSH_DIR/id_ed25519.pub"
  echo ""
  echo "2. Clé publique Wireguard Client A (à configurer côté serveur VPN client) :"
  echo "$wg_pub"
  echo "=========================================================="
  echo ""
  echo "💡 Pour pousser ce secret Wireguard dans votre MicroVM client-a :"
  echo "   cat ~/.secrets/wireguard_client_a_private_key | ssh root@client-a.local 'mkdir -p /persistent/secrets/ && cat > /persistent/secrets/wireguard_client_a_private_key && chmod 600 /persistent/secrets/wireguard_client_a_private_key'"

elif [ "$choice" = "2" ]; then
  echo ""
  echo "--- 🔄 Procédure d'importation de clés existantes ---"
  echo ""
  echo "Pour migrer vos secrets existants, veuillez copier manuellement vos fichiers dans les répertoires appropriés :"
  echo ""
  echo "1️⃣ Clés SSH d'accès (sur l'hôte) :"
  echo "  - Chemin de la clé privée : ~/.ssh/id_ed25519"
  echo "  - Chemin de la clé publique : ~/.ssh/id_ed25519.pub"
  echo "  - Commandes recommandées :"
  echo "      mkdir -p ~/.ssh && chmod 700 ~/.ssh"
  echo "      # Copiez votre fichier clé privée, puis :"
  echo "      chmod 600 ~/.ssh/id_ed25519"
  echo ""
  echo "2️⃣ Clés VPN Wireguard (à copier dans la MicroVM) :"
  echo "  - Chemin cible dans la MicroVM : /persistent/secrets/wireguard_client_a_private_key"
  echo "  - Exemple pour pousser la clé depuis l'hôte :"
  echo "      ssh root@client-a.local 'mkdir -p /persistent/secrets/ && chmod 700 /persistent/secrets/'"
  echo "      scp /chemin/vers/votre/cle/wg root@client-a.local:/persistent/secrets/wireguard_client_a_private_key"
  echo "      ssh root@client-a.local 'chmod 600 /persistent/secrets/wireguard_client_a_private_key'"
  echo ""
  echo "💡 Une fois ces opérations effectuées, vos environnements prendront automatiquement en compte ces secrets."

else
  echo "❌ Choix invalide." >&2
  exit 1
fi

# 3. Création automatique du répertoire de workspace requis pour le partage de fichiers avec la VM
if [ ! -d "$WORKSPACE_DIR" ]; then
  echo ""
  echo "--- 📁 Création du workspace de développement ---"
  mkdir -p "$WORKSPACE_DIR"
  echo "✅ Répertoire de workspace créé sous $WORKSPACE_DIR"
fi

# 4. Copie de la clé publique SSH vers le workspace pour authentification automatique de la VM
if [ -f "$SSH_DIR/id_ed25519.pub" ]; then
  cp "$SSH_DIR/id_ed25519.pub" "$WORKSPACE_DIR/authorized_keys"
  chmod 644 "$WORKSPACE_DIR/authorized_keys"
  echo "✅ Clé publique SSH synchronisée avec le workspace pour la VM."
fi

echo ""
echo "🎉 Initialisation de la station de travail terminée !"
