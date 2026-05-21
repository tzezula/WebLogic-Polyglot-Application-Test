#!/usr/bin/env bash
set -euo pipefail

# Starts the local WebLogic 14.1.1 base_domain with Oracle GraalVM JDK 21.
# The Truffle fallback runtime avoids mixing the Maven Central Graal Polyglot 24.1
# runtime inside the applications with the Truffle/JVMCI bits bundled in the JDK.

export JAVA_HOME="/home/tzezula/.sdkman/candidates/java/21.0.11-graal"
export JAVA_VENDOR="Oracle"
export VM_TYPE="HotSpot"

export USER_MEM_ARGS="${USER_MEM_ARGS:--Xms512m -Xmx1536m -XX:CompileThreshold=8000 -XX:-UseJVMCICompiler}"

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

export JAVA_OPTIONS="${JAVA_OPTIONS:-} -Dtruffle.UseFallbackRuntime=true -Dpolyglot.engine.WarnInterpreterOnly=false ${JAVA21_OPENS}"

DOMAIN_HOME="${DOMAIN_HOME:-/home/tzezula/oracle/Middleware/Oracle_Home/user_projects/domains/base_domain}"
exec "${DOMAIN_HOME}/startWebLogic.sh" "$@"
