# Web app example

HTML pages and a JSON API over one in-memory store of users, laid out in folders the way a real app would be.

```
webapp/
  zi.toml                     the module's root is src/
  src/
    main.zi                   starts the server (port from the first argument, else 8080)
    routes.zi                 every route and the controller method that answers it
    Models/
      User.zi                 a user, and its JSON form
      UserStore.zi            the users in memory, safe to use from several requests at once
    Controllers/
      HomeController.zi       GET /
      UserController.zi       GET /users, GET /users/:id, POST /users (a form)
      ApiController.zi        GET /api/users, GET /api/users/:id, POST /api/users (JSON)
      params.zi               helpers the controllers share (:id, form bodies)
    Views/
      layout.zi               the page around every view, and HTML escaping
      home.zi                 the home page
      users.zi                the user list with its form, and one user
  test/
    Models/
      UserStoreTest.zi        tests for the store (zi test)
```

Each folder is a namespace: `Controllers/UserController.zi` declares `Controllers.UserController`, and `routes.zi`
imports it with `import Controllers.{HomeController, UserController, ApiController};`. Files in one folder see each
other without imports (the controllers use `idParam` from `params.zi` directly).

## Run it

```
zi run examples/webapp
zi run examples/webapp -- 9000
```

Then open http://127.0.0.1:8080, or call the API:

```
curl http://127.0.0.1:8080/api/users
curl -X POST -H "Content-Type: application/json" -d '{"name":"Linus","email":"linus@example.com"}' http://127.0.0.1:8080/api/users
curl -X POST -d "name=Grace+Hopper&email=grace%40example.com" http://127.0.0.1:8080/users
```

A bad JSON body gets `400` with `{"error": "..."}`; an unknown user gets `404`.

## Test it

```
zi test examples/webapp
```

`test/Models/UserStoreTest.zi` holds the tests: functions marked `@Test`, using the checks of `Std.Test`. Files under
`test/` are in the `Test` namespace (`Test.Models` here) and import what they test; `zi build` and `zi run` leave the
folder out.
