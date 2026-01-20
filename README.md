# Enforcing Client Identification Headers via Rhai Scripting

This example repo provides a minimal demonstration of using a Rhai script to validate that incoming requests contain the `apollographql-client-name` and `apollographql-client-version` headers used for metrics collection with GraphOS.

## Running the Example

1. Run the subgraph from the `/subgraph` directory with `npm run dev`
2. In the `/router` directory, download the router by running `./download_router.sh`
3. In the `/router` directory, compose the schema by running `./create_local_schema.sh`
4. In the `/router` directory, run the router by running `./start_router.sh`

Now if you run this code in the browser (http://127.0.0.1:4000/), you can send through a graphql request and observe that without the client headers, an error will be thrown. Note that this example also enforces the client name to be `apollo-client` or `retail-website`.

## Code Highlights

The most notable portion of this code is found in the `/router` directory. In the router-config.yaml, rhai scripts are enabled and it points to the `rhai/main.rhai` script as the entry point.

## Sample Log statement:
{"timestamp":"2026-01-20T20:14:50.551570000Z","level":"INFO","trace_id":"93519336eff06d5ae276871054fdccad","span_id":"9b248f93f54544d5","message":"router_response trace_id=93519336eff06d5ae276871054fdccad operation_name=Hello status=200 request_headers=host: 127.0.0.1:4000\nuser-agent: curl/8.7.1\naccept: */*\ncontent-type: application/json\napollographql-client-name: apollo-client\napollographql-client-version: 1.2.3\ncontent-length: 57\n","target":"rhai/main.rhai","target":"apollo_router::plugins::rhai::engine","spans":[{"http.route":"/","http.request.method":"POST","http.request.method":"POST","http.request.method":"POST","http.route":"/","url.path":"/","client.name":"apollo-client","client.version":"1.2.3","name":"router"}],"resource":{"service.version":"2.10.0","service.name":"unknown_service:router","process.executable.name":"router"}}

{"timestamp":"2026-01-20T20:19:28.437901000Z","level":"INFO","trace_id":"efb8d359875f1dbdf3a70569a8dd8970","span_id":"7a53abb783b1eabd","message":"{\"event\":\"router_response\",\"operation_name\":\"Hello\",\"request_headers\":{},\"request_headers_raw\":\"host: 127.0.0.1:4000\\nuser-agent: curl/8.7.1\\naccept: */*\\ncontent-type: application/json\\napollographql-client-name: apollo-client\\napollographql-client-version: 9.9.9\\ncontent-length: 57\\n\",\"status\":\"200\",\"trace_id\":\"efb8d359875f1dbdf3a70569a8dd8970\"}","target":"rhai/main.rhai","target":"apollo_router::plugins::rhai::engine","spans":[{"http.route":"/","http.request.method":"POST","http.request.method":"POST","http.request.method":"POST","http.route":"/","url.path":"/","client.name":"apollo-client","client.version":"9.9.9","name":"router"}],"resource":{"service.version":"2.10.0","process.executable.name":"router","service.name":"unknown_service:router"}}
