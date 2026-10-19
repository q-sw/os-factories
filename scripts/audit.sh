#!/usr/bin/env bash
# ==============================================================================
# Script d'audit de conformité OpenSCAP - OS Factory
# ==============================================================================
# Évalue la conformité de sécurité (ANSSI / CIS) sur une image disque (.raw)
# ou un répertoire chroot sans altérer l'image inspectée.
# ==============================================================================

set -euo pipefail

if [ "$#" -lt 2 ]; then
    echo "Usage: $0 <chemin_image> <distribution> [niveau_securite]" >&2
    echo "Exemple: $0 mkosi/mkosi.output/Ubuntu-anssi-r_1.0.0_x86-64.raw ubuntu reinforced" >&2
    exit 1
fi

IMAGE_PATH="$1"
DISTRO="${2:-ubuntu}"
LEVEL="${3:-intermediary}"

# Validation de l'existence de l'image
if [ ! -f "$IMAGE_PATH" ] && [ ! -d "$IMAGE_PATH" ]; then
    echo "Erreur: L'image cible n'existe pas au chemin indiqué : ${IMAGE_PATH}" >&2
    exit 1
fi

# Détermination du fichier SCAP datastream local
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
CONTENT_DIR="${REPO_ROOT}/resources/content"

if [ "$DISTRO" = "ubuntu" ]; then
    if [ -f "${CONTENT_DIR}/ssg-ubuntu2404-ds.xml" ]; then
        SCAP_FILE="${CONTENT_DIR}/ssg-ubuntu2404-ds.xml"
    else
        SCAP_FILE="${CONTENT_DIR}/ssg-ubuntu2204-ds.xml"
    fi

    # Détection automatique du profil Workstation (GNOME) ou Server
    TARGET_TYPE="${4:-}"
    if [ -z "$TARGET_TYPE" ]; then
        if [[ "$IMAGE_PATH" =~ gnome ]]; then
            TARGET_TYPE="workstation"
        else
            TARGET_TYPE="server"
        fi
    fi

    if [ "$LEVEL" = "minimal" ] || [ "$LEVEL" = "intermediary" ]; then
        SCAP_PROFILE="xccdf_org.ssgproject.content_profile_cis_level1_${TARGET_TYPE}"
    else
        SCAP_PROFILE="xccdf_org.ssgproject.content_profile_cis_level2_${TARGET_TYPE}"
    fi
elif [ "$DISTRO" = "debian" ]; then
    SCAP_FILE="${CONTENT_DIR}/ssg-debian12-ds.xml"
    if [ "$LEVEL" = "minimal" ]; then
        SCAP_PROFILE="xccdf_org.ssgproject.content_profile_anssi_bp28_minimal"
    elif [ "$LEVEL" = "intermediary" ]; then
        SCAP_PROFILE="xccdf_org.ssgproject.content_profile_anssi_bp28_intermediary"
    elif [ "$LEVEL" = "reinforced" ]; then
        SCAP_PROFILE="xccdf_org.ssgproject.content_profile_anssi_bp28_enhanced"
    else
        SCAP_PROFILE="xccdf_org.ssgproject.content_profile_anssi_bp28_high"
    fi
else
    echo "Erreur: Distribution non supportée : ${DISTRO}" >&2
    exit 1
fi

if [ ! -f "$SCAP_FILE" ]; then
    echo "Erreur: Datastream SCAP introuvable : ${SCAP_FILE}" >&2
    exit 1
fi

# Vérification de l'outil oscap-chroot
if ! command -v oscap-chroot &>/dev/null; then
    echo "Erreur: 'oscap-chroot' est requis mais introuvable dans PATH." >&2
    echo "Astuce: Exécutez via Nix avec : nix shell nixpkgs#openscap --command $0 $@" >&2
    exit 1
fi

# Préparation du point de montage si image disque (.raw)
TARGET_CHROOT=""
TEMP_MOUNT=""

cleanup() {
    if [ -n "$TEMP_MOUNT" ] && [ -d "$TEMP_MOUNT" ]; then
        echo "Démontage de l'image disque..."
        if command -v systemd-dissect &>/dev/null; then
            systemd-dissect --umount "$TEMP_MOUNT" 2>/dev/null || umount -R "$TEMP_MOUNT" 2>/dev/null || true
        else
            umount -R "$TEMP_MOUNT" 2>/dev/null || true
        fi
        rmdir "$TEMP_MOUNT" 2>/dev/null || true
    fi
}
trap cleanup EXIT

if [ -f "$IMAGE_PATH" ]; then
    echo "Image disque brute détectée (.raw). Montage sécurisé..."
    TEMP_MOUNT=$(mktemp -d /tmp/os-factory-audit.XXXXXX)
    if command -v systemd-dissect &>/dev/null; then
        systemd-dissect --mount "$IMAGE_PATH" "$TEMP_MOUNT"
    else
        mount -o ro,loop "$IMAGE_PATH" "$TEMP_MOUNT"
    fi
    TARGET_CHROOT="$TEMP_MOUNT"
else
    TARGET_CHROOT="$IMAGE_PATH"
fi

# Préparation du répertoire des rapports
IMAGE_BASENAME="$(basename "$IMAGE_PATH" .raw)"
REPORT_DIR="${REPO_ROOT}/mkosi/mkosi.output/reports"
mkdir -p "$REPORT_DIR"
REPORT_FILE="${REPORT_DIR}/audit-${IMAGE_BASENAME}-${LEVEL}.html"
RESULTS_FILE="${REPORT_DIR}/audit-${IMAGE_BASENAME}-${LEVEL}.xml"

echo "======================================================================"
echo "Lancement de l'audit OpenSCAP de conformité"
echo "Cible   : ${IMAGE_PATH}"
echo "Fichier : ${SCAP_FILE}"
echo "Profil  : ${SCAP_PROFILE}"
echo "Rapports: ${REPORT_FILE}"
echo "======================================================================"

set +e
oscap-chroot "$TARGET_CHROOT" xccdf eval \
    --profile "$SCAP_PROFILE" \
    --report "$REPORT_FILE" \
    --results "$RESULTS_FILE" \
    "$SCAP_FILE"
OSCAP_RC=$?
set -e

echo "Audit terminé. Code retour OpenSCAP : ${OSCAP_RC}"
echo "  - Rapport HTML : ${REPORT_FILE}"
echo "  - Résultats XML: ${RESULTS_FILE}"

if [ "$OSCAP_RC" -eq 0 ]; then
    echo "🟢 SUCCÈS : L'image est 100% conforme au profil de sécurité."
    exit 0
elif [ "$OSCAP_RC" -eq 2 ]; then
    echo "🟡 ALERTE : Des écarts de conformité ont été relevés (voir rapport HTML)."
    exit 0
else
    echo "🔴 ERREUR : Échec de l'exécution d'OpenSCAP."
    exit "$OSCAP_RC"
fi
