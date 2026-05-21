#!/usr/bin/env bash
set -euo pipefail

# Starts the local WebLogic 14.1.1 base_domain with Oracle GraalVM JDK 21.
# Enable JVMCI and the JVMCI native library so Truffle uses libgraal compilation
# rather than the fallback runtime or Java-hosted compiler path.

export JAVA_HOME="${HOME}/.sdkman/candidates/java/21.0.11-graal"
export JAVA_VENDOR="Oracle"
export VM_TYPE="HotSpot"

export USER_MEM_ARGS="${USER_MEM_ARGS:--Xms512m -Xmx1536m -XX:CompileThreshold=8000 -XX:+EnableJVMCI -XX:+UseJVMCINativeLibrary}"

GRAAL_POLYGLOT_LIB_DIR="${GRAAL_POLYGLOT_LIB_DIR:-${HOME}/oracle/graal-polyglot-24.1/lib}"
if [ ! -d "${GRAAL_POLYGLOT_LIB_DIR}" ]; then
    echo "Graal Polyglot PRE_CLASSPATH directory not found: ${GRAAL_POLYGLOT_LIB_DIR}" >&2
    exit 1
fi
GRAAL_POLYGLOT_CLASSPATH="$(find "${GRAAL_POLYGLOT_LIB_DIR}" -maxdepth 1 -name '*.jar' -type f | sort | paste -sd: -)"
if [ -z "${GRAAL_POLYGLOT_CLASSPATH}" ]; then
    echo "No Graal Polyglot jars found in ${GRAAL_POLYGLOT_LIB_DIR}" >&2
    exit 1
fi
export PRE_CLASSPATH="${GRAAL_POLYGLOT_CLASSPATH}${PRE_CLASSPATH:+:${PRE_CLASSPATH}}"

JAVA21_OPENS="--add-opens=java.base/java.lang=ALL-UNNAMED \
--add-opens=java.base/java.lang.reflect=ALL-UNNAMED \
--add-opens=java.base/java.io=ALL-UNNAMED \
--add-opens=java.base/java.net=ALL-UNNAMED \
--add-opens=java.base/java.nio=ALL-UNNAMED \
--add-opens=java.base/java.util=ALL-UNNAMED \
--add-opens=java.base/java.util.concurrent=ALL-UNNAMED \
--add-opens=java.base/java.security=ALL-UNNAMED \
--add-opens=java.base/sun.nio.ch=ALL-UNNAMED \
--add-opens=java.management/sun.management=ALL-UNNAMED \
--add-opens=java.rmi/sun.rmi.transport=ALL-UNNAMED \
--add-exports=java.base/sun.security.util=ALL-UNNAMED \
--add-exports=java.base/sun.security.x509=ALL-UNNAMED \
--add-exports=java.naming/com.sun.jndi.ldap=ALL-UNNAMED"

export JAVA_OPTIONS="${JAVA_OPTIONS:-} ${JAVA21_OPENS}"

DOMAIN_HOME="${DOMAIN_HOME:-${HOME}/oracle/Middleware/Oracle_Home/user_projects/domains/base_domain}"
exec "${DOMAIN_HOME}/startWebLogic.sh" "$@"
