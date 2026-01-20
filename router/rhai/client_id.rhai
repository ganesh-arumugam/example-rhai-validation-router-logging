fn process_request(request) {
  print("processing request", request);
  let valid_client_names = ["apollo-client", "retail-website"];

   try {
        let id = traceid();
        print(`id: ${id}`);

        // let connection_params = id;
        // log_error(`ConnectionParams: ${connection_params}`);
    }
    catch(err)
    {
        // log any errors
        print(`span id error: ${err}`);
    }

  if ("apollographql-client-version" in request.headers && "apollographql-client-name" in request.headers) {
    let client_header = request.headers["apollographql-client-version"];
    let name_header = request.headers["apollographql-client-name"];
  
    if !valid_client_names.contains(name_header) {
      print("Invalid client name provided");
      throw #{
        status: 401,
        message: "Invalid client name provided"
      };
    }

    if client_header == "" {
      print("No client version provided");
      throw #{
        status: 401,
        message: "No client version provided"
      };
    }
  }
  else {
    print("No client headers set. Please provide headers: apollographql-client-name and apollographql-client-version");
    throw #{
      status: 401,
      message: "No client headers set. Please provide headers: apollographql-client-name and apollographql-client-version"
    };
  }    
}