// At the supergraph_service stage, register callbacks for processing requests
fn supergraph_service(service) {
    const request_callback = Fn("process_request"); // This is standard Rhai functionality for creating a function pointer
    service.map_request(request_callback); // Register the callback
}
// Generate a log for each request
fn process_request(request) {
    log_info("this is info level log message");
    try {
        let id = traceid();
        print(`id: ${id}`);
        //let b = id;
        //log_info(`After assigning Id ${b}`);
        log_info(`Type of TraceID: ${type_of(id)}`);

        request.context["contextual"] = id.to_string(); // Adds value 42 to the context with key "contextual"
        print(`${request.context["contextual"]}`); 

        // Capture request headers + operation name for later logging during Router Response stage.
        // (Router Response callback doesn't reliably have access to the full request object.)
        // Best-effort: store headers as a map for JSON logging; always also keep a raw string fallback.
        request.context["req_headers_raw"] = `${request.headers}`;
        let headers_map = #{};
        try {
            for k in request.headers.keys() {
                headers_map[k] = request.headers[k];
            }
        } catch (err) {
            // If iterating headers isn't supported in this Router/Rhai version, keep map empty.
            headers_map = #{};
        }
        request.context["req_headers"] = headers_map;
        let op_name = "";
        if request.body != () && request.body.operation_name != () {
            op_name = request.body.operation_name;
        }
        request.context["operation_name"] = op_name;

        //let connection_params["traceparent"] = id;
        //log_info(`ConnectionParams: ${connection_params}`);
    }
    catch(err)
    {
        // log any errors
        log_error(`span id error: ${err}`);
    }
}

// At the router_service stage, register callbacks for processing responses
fn router_service(service) {
    const response_callback = Fn("process_response");
    service.map_response(response_callback);
}

// Process and log response with custom request and response values
fn process_response(response) {
    try {
        // Only log once (important for @defer/streams where multiple responses may be emitted).
        if !response.is_primary() {
            return;
        }

        // Extract values from context captured during the request stage.
        let trace_id = "";
        if ("contextual" in response.context) {
            trace_id = response.context["contextual"];
        }

        let operation_name = "";
        if ("operation_name" in response.context) {
            operation_name = response.context["operation_name"];
        }

        let req_headers = #{};
        if ("req_headers" in response.context) {
            req_headers = response.context["req_headers"];
        }

        let req_headers_raw = "";
        if ("req_headers_raw" in response.context) {
            req_headers_raw = response.context["req_headers_raw"];
        }

        let status_code = response.status_code.to_string();

        // Single JSON log entry (as a JSON string in the Router log message).
        // Note: we include both `request_headers` (map) and `request_headers_raw` (string fallback).
        let payload = #{
            event: "router_response",
            trace_id: trace_id,
            operation_name: operation_name,
            status: status_code,
            request_headers: req_headers,
            request_headers_raw: req_headers_raw,
        };
        log_info(payload.to_json());
    }
    catch(err) {
        log_error(`Error in response logging: ${err}`);
    }
}
