#!/usr/bin/env bash
set -euo pipefail

# Builds the three EARs and copies them into the development-mode WebLogic
# autodeploy directory. WebLogic picks them up automatically when the
# AdminServer is running.

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOMAIN_HOME="${DOMAIN_HOME:-/home/tzezula/oracle/Middleware/Oracle_Home/user_projects/domains/base_domain}"
AUTODEPLOY_DIR="${DOMAIN_HOME}/autodeploy"

mkdir -p "${AUTODEPLOY_DIR}"

for app in alpha beta gamma; do
  project="polyglot-${app}"
  echo "Building ${project}..."
  (cd "${ROOT_DIR}/${project}" && mvn -q clean package)
  cp -f "${ROOT_DIR}/${project}/${project}-ear/target/${project}.ear" "${AUTODEPLOY_DIR}/"
  echo "Copied ${project}.ear to ${AUTODEPLOY_DIR}"
done
