package com.example.weblogic.alpha.rest;

import org.graalvm.polyglot.Context;
import org.graalvm.polyglot.Engine;
import org.graalvm.polyglot.PolyglotException;
import org.graalvm.polyglot.Value;

import javax.json.Json;
import javax.json.JsonObject;
import javax.ws.rs.Consumes;
import javax.ws.rs.PUT;
import javax.ws.rs.Path;
import javax.ws.rs.Produces;
import javax.ws.rs.core.MediaType;
import javax.ws.rs.core.Response;

@Path("polyglot")
public class PolyglotResource {
    private static final String APPLICATION_NAME = "polyglot-alpha";
    private static final String LANGUAGE_ID = "js";

    @PUT
    @Path("eval")
    @Consumes(MediaType.TEXT_PLAIN)
    @Produces(MediaType.APPLICATION_JSON)
    public Response eval(String requestBody) {
        String query = requestBody == null ? "" : requestBody;

        try (Context context = Context.newBuilder(LANGUAGE_ID).build()) {
            Value value = context.eval(LANGUAGE_ID, query);
            return Response.ok(payload(context.getEngine(),query, stringify(value)).toString(), MediaType.APPLICATION_JSON).build();
        } catch (PolyglotException ex) {
            return Response.status(Response.Status.BAD_REQUEST)
                    .type(MediaType.APPLICATION_JSON_TYPE)
                    .entity(payload(null, query, ex.getMessage()).toString())
                    .build();
        }
    }

    private JsonObject payload(Engine engine, String query, String response) {
        return Json.createObjectBuilder()
                .add("app-name", APPLICATION_NAME)
                .add("java", System.getProperty("java.vendor") + "-" + System.getProperty("java.version"))
                .add("polyglot", engine != null ? engine.getVersion() : "unknown")
                .add("ear-classloader", classLoaderName(getClass().getClassLoader()))
                .add("polyglot-classloader", classLoaderName(Engine.class.getClassLoader()))
                .add("query", query)
                .add("response", response == null ? "" : response)
                .build();
    }

    private static String stringify(Value value) {
        if (value == null || value.isNull()) {
            return "null";
        }
        if (value.isString()) {
            return value.asString();
        }
        return value.toString();
    }

    private static String classLoaderName(ClassLoader classLoader) {
        return classLoader == null ? "bootstrap" : classLoader.toString();
    }
}
