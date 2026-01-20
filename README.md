# Enforcing Client Identification Headers via Rhai Scripting

This example repo provides a minimal demonstration of using a Rhai script to validate that incoming requests contain the `apollographql-client-name` and `apollographql-client-version` headers used for metrics collection with GraphOS.

## Prerequisites

- Node.js + npm
- Apollo Rover (for composing the local supergraph)

Install/upgrade Rover (macOS/Linux):

```bash
curl -sSL https://rover.apollo.dev/nix/latest | sh -s -- --force --elv2-license accept
```

## Running the Example

1. Run the subgraph from the `/subgraph` directory:

```bash
cd subgraph
npm run dev
```

2. In the `/router` directory, download the latest router binary:

```bash
cd router
./download_router.sh
```

3. Compose the local supergraph schema:

```bash
./create_local_schema.sh
```

4. Run the router:

```bash
./start_router.sh
```

Now if you open `http://127.0.0.1:4000/` in the browser (or send requests via `curl`), you can send a GraphQL request and observe that without the client headers, an error is thrown. This example also enforces the client name to be `apollo-client` or `retail-website`.

## Code Highlights

The most notable portion of this code is found in the `/router` directory. In the router-config.yaml, rhai scripts are enabled and it points to the `rhai/main.rhai` script as the entry point.

- **Router config**: `router/router-config.yaml`
- **Rhai entry point**: `router/rhai/main.rhai`
- **What the Rhai script does**:
  - Validates required client identification headers
  - Emits a single Router Response-stage log entry with `operation_name`, `status`, and `request_headers_raw`

## Sample request

```bash
curl -sS -X POST http://127.0.0.1:4000/ \
  -H 'content-type: application/json' \
  -H 'apollographql-client-name: apollo-client' \
  -H 'apollographql-client-version: 9.9.9' \
  --data-binary '{"operationName":"Hello","query":"query Hello { hello }"}'
```

## Sample log statement

```json
{"timestamp":"2026-01-20T20:26:49.190962000Z","level":"INFO","trace_id":"d638cdd144c40d1d9020102a06c1a3d7","span_id":"0a758ca4d8dcfbca","message":"{\"event\":\"router_response\",\"operation_name\":\"Hello\",\"request_headers_raw\":\"host: 127.0.0.1:4000\\nuser-agent: curl/8.7.1\\naccept: */*\\ncontent-type: application/json\\napollographql-client-name: apollo-client\\napollographql-client-version: 9.9.9\\ncontent-length: 57\\n\",\"status\":\"200\",\"trace_id\":\"d638cdd144c40d1d9020102a06c1a3d7\"}","target":"rhai/main.rhai","target":"apollo_router::plugins::rhai::engine","spans":[{"http.route":"/","http.request.method":"POST","http.request.method":"POST","http.request.method":"POST","http.route":"/","url.path":"/","client.name":"apollo-client","client.version":"9.9.9","name":"router"}],"resource":{"service.name":"unknown_service:router","service.version":"2.10.0","process.executable.name":"router"}}
```
