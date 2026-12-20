#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SPEC_FILE="${SCRIPT_DIR}/webapp-edu.spec"
BUILD_DIR="${SCRIPT_DIR}/build"

if ! command -v rpmbuild >/dev/null 2>&1; then
    echo "Erreur : 'rpmbuild' est introuvable. Installe-le avec : sudo dnf install rpm-build" >&2
    exit 1
fi

if [ ! -f "${SPEC_FILE}" ]; then
    echo "Erreur : fichier spec introuvable : ${SPEC_FILE}" >&2
    exit 1
fi

MODE="${1:-all}"

case "${MODE}" in
    clean)
        echo "Nettoyage de ${BUILD_DIR}..."
        rm -rf "${BUILD_DIR}"
        echo "Terminé."
        exit 0
        ;;
    srpm|-s|--srpm)
        RPMBUILD_FLAG="-bs"
        ;;
    all|rpm|-a|--all)
        RPMBUILD_FLAG="-ba"
        ;;
    -h|--help)
        cat <<EOF
Usage: $(basename "$0") [all|srpm|clean]

  all   Construit le SRPM et les RPMs binaires (par défaut)
  srpm  Construit uniquement le SRPM (prêt pour Copr)
  clean Supprime le dossier build/
EOF
        exit 0
        ;;
    *)
        echo "Option inconnue : ${MODE}. Utilise --help pour l'aide." >&2
        exit 1
        ;;
esac

mkdir -p "${BUILD_DIR}/"{BUILD,BUILDROOT,RPMS,SOURCES,SPECS,SRPMS}

echo "Construction des paquets depuis ${SPEC_FILE}..."
rpmbuild "${RPMBUILD_FLAG}" \
    --define "_topdir ${BUILD_DIR}" \
    --define "_sourcedir ${SCRIPT_DIR}" \
    "${SPEC_FILE}"

echo ""
echo "Paquets générés dans ${BUILD_DIR} :"
find "${BUILD_DIR}/SRPMS" "${BUILD_DIR}/RPMS" -type f -name '*.rpm' 2>/dev/null | sort
