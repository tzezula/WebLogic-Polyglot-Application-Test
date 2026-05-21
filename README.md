# WebLogic Graal Polyglot REST Enterprise Applications

This workspace contains three independent Maven enterprise Java projects:

- `polyglot-alpha`
- `polyglot-beta`
- `polyglot-gamma`

Each project builds an EAR containing one JAX-RS WAR that can be deployed to Oracle WebLogic.  The WAR includes GraalVM Polyglot API and Graal JavaScript dependencies from Maven Central using version `24.1.0`.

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

## REST endpoints

After deploying the EARs to WebLogic, call:

- `PUT /polyglot-alpha/api/polyglot/eval`
- `PUT /polyglot-beta/api/polyglot/eval`
- `PUT /polyglot-gamma/api/polyglot/eval`

The request body is evaluated as Graal JavaScript with `Context.eval("js", requestBody)`.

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
