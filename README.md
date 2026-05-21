# WebLogic Graal Polyglot REST Enterprise Applications

This workspace contains three independent Maven enterprise Java projects:

- `polyglot-alpha`
- `polyglot-beta`
- `polyglot-gamma`

Each project builds an EAR containing one JAX-RS WAR that can be deployed to Oracle WebLogic. The applications expose a small REST endpoint that evaluates the PUT request body with the Graal Polyglot API and returns JSON containing the query, response, application name, EAR classloader, and Polyglot `Engine` classloader.

The applications are intended to run on Oracle WebLogic 14.1.1 with Oracle GraalVM JDK 21:

Graal Polyglot and JavaScript dependencies are Maven Central artifacts using version `24.1.0`.

## Build

Build each project independently:

```bash
cd polyglot-alpha && mvn clean package
cd ../polyglot-beta && mvn clean package
cd ../polyglot-gamma && mvn clean package
```

EAR outputs:

- `polyglot-alpha/polyglot-alpha-ear/target/polyglot-alpha.ear`
- `polyglot-beta/polyglot-beta-ear/target/polyglot-beta.ear`
- `polyglot-gamma/polyglot-gamma-ear/target/polyglot-gamma.ear`

A helper script rebuilds all three:

```bash
./deploy-to-weblogic-autodeploy.sh
```

## REST endpoints

After deploying the EARs to WebLogic, call:

- `PUT /polyglot-alpha/api/polyglot/eval`
- `PUT /polyglot-beta/api/polyglot/eval`
- `PUT /polyglot-gamma/api/polyglot/eval`

The request body is evaluated as Graal JavaScript with:

```java
Context.eval("js", requestBody)
```

Example:

```bash
curl -X PUT \
  -H 'Content-Type: text/plain' \
  --data '21 * 2' \
  http://localhost:7001/polyglot-alpha/api/polyglot/eval
```

Response shape:

```json
{
  "query": "21 * 2",
  "response": "42",
  "app-name": "polyglot-alpha",
  "ear-classloader": "<resource class loader>",
  "polyglot-classloader": "<org.graalvm.polyglot.Engine class loader>"
}
```

The projects compile for Java 17 and use Java EE 8 (`javax.*`) APIs provided by WebLogic.

## Running on WebLogic with GraalVM JDK 21

There are two runtime modes, captured in separate branches.

### 1. GraalVM JDK 21 + fallback Truffle runtime

Use this mode from the `graalvm-21+fallback` branch.

This is the original application-packaged setup: each EAR/WAR carries its own Maven Central Graal Polyglot / Truffle / JavaScript `24.1.0` jars. It does **not** use `PRE_CLASSPATH`.

Start WebLogic with fallback runtime enabled:

```text
-Dtruffle.UseFallbackRuntime=true
-Dpolyglot.engine.WarnInterpreterOnly=false
```

The optimized Truffle/JVMCI path has a classloading conflict in this layout: WebLogic may load Truffle classes from the deployed EAR while GraalVM JDK compiler classes come from the JDK/platform modules. That can lead to type-identity errors such as `ClassCastException` between app-loaded Truffle API classes and JDK-loaded compiler classes.

This conflict does **not** affect fallback Truffle runtime, because fallback mode avoids the JVMCI/libgraal compiler integration path. It also avoids loading the `truffle_attach` native library from multiple EAR classloaders.

Expected endpoint result:

```bash
curl -X PUT -H 'Content-Type: text/plain' --data '21 * 2' \
  http://localhost:7001/polyglot-alpha/api/polyglot/eval
```

```json
{
  "response": "42"
}
```

### 2. GraalVM JDK 21 + optimized Truffle runtime

Use this mode from the `graalvm-21+optimized` branch.

Optimized runtime needs a different layout. Graal Polyglot / Truffle / JavaScript `24.1.0` jars are placed on WebLogic `PRE_CLASSPATH`, for example:

```text
${HOME}/oracle/graal-polyglot-24.1/lib/*.jar
```

Populate that directory with:

```bash
./setup-graal-polyglot-preclasspath.sh
```

Equivalent Maven command:

```bash
TMP_DIR=$(mktemp -d)
cat > "${TMP_DIR}/pom.xml" <<'EOF'
<project xmlns="http://maven.apache.org/POM/4.0.0">
  <modelVersion>4.0.0</modelVersion>
  <groupId>com.example.weblogic</groupId>
  <artifactId>graal-polyglot-preclasspath</artifactId>
  <version>1.0.0</version>
  <dependencies>
    <dependency>
      <groupId>org.graalvm.polyglot</groupId>
      <artifactId>polyglot</artifactId>
      <version>24.1.0</version>
    </dependency>
    <dependency>
      <groupId>org.graalvm.polyglot</groupId>
      <artifactId>js</artifactId>
      <version>24.1.0</version>
      <type>pom</type>
    </dependency>
  </dependencies>
</project>
EOF
mvn -q -f "${TMP_DIR}/pom.xml" dependency:copy-dependencies \
  -DincludeScope=runtime \
  -DoutputDirectory="${HOME}/oracle/graal-polyglot-24.1/lib"
find "${HOME}/oracle/graal-polyglot-24.1/lib" -name '*.pom' -delete
rm -rf "${TMP_DIR}"
```

Required jars on `PRE_CLASSPATH` are:

- `polyglot-24.1.0.jar`
- `js-language-24.1.0.jar`
- `regex-24.1.0.jar`
- `truffle-api-24.1.0.jar`
- `truffle-runtime-24.1.0.jar`
- `truffle-compiler-24.1.0.jar`
- `truffle-enterprise-24.1.0.jar`
- `collections-24.1.0.jar`
- `nativeimage-24.1.0.jar`
- `word-24.1.0.jar`
- `icu4j-24.1.0.jar`
- `jniutils-24.1.0.jar`
- `nativebridge-24.1.0.jar`

The application WARs do not package those Graal/Truffle jars. This makes all EARs use the same server-level Polyglot classloader, avoiding:

```text
UnsatisfiedLinkError: libtruffleattach.so already loaded in another classloader
```

Start WebLogic with libgraal/JVMCI native library enabled:

```text
-XX:+EnableJVMCI
-XX:+UseJVMCINativeLibrary
```

It should not use:

```text
-Dtruffle.UseFallbackRuntime=true
-Dpolyglotimpl.DisableVersionChecks=true
-XX:-UseJVMCICompiler
```

Expected endpoint result includes a server-level Polyglot classloader:

```json
{
  "response": "42",
  "polyglot-classloader": "PolicyClassLoader 'weblogic-launcher' ..."
}
```
