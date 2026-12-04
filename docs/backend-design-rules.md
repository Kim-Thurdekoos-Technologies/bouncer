# Backend design rules

These are general rules for the backend of a web app built here. They sit beside
[ui-design-rules.md](ui-design-rules.md), and several UI rules depend on them.

The sources are Amit's two apps, Lekha (`openteams-ai/lekha`) and Pustak (`openteams-ai/pustak`),
the Nebari pack template (`nebari-dev/software-pack-template`, which tracks nebari-operator
`v0.1.0-alpha.19`), and OpenTrack's Nebari sign-in notes (`openteams-ai/opentrack`,
`docs/setup/nebari.md`). The source documents were read critically. Where a rule departs from
them, the section "Where the sources fall short" says why.

Two decisions shape the roles and deployment rules. Mia made them on 2 December 2026:

- Roles live in the app for now, and the app is built so that roles can later be inherited from
  Nebari.
- The repo carries Nebari pack scaffolding from the first commit, so the pack can grow with the
  app.

## The API

1. **The API document comes first.** One OpenAPI file is written by hand and changes before the
   code does. The server types, the request validator, the web app's client and the command-line
   client are generated from it. A test fails when the server has a route that the document lacks.
2. **The web app uses only the public API.** There are no private endpoints, so an agent can do
   whatever a person can do on a screen.
3. **One error shape.** Every error has a type, a stable code, a message, the field at fault, a
   hint that says how to fix the request, and a request id. Clients branch on the code. A test
   fails when the server can return a code that the error page does not list.
4. **One set of conventions, written down once.** Choose the path prefix, the field casing, the
   id format, the date format and the list format on the first day. Lekha's set is a good
   default: `/v1`, snake_case, ids with a type prefix, cursor pages, money in minor units,
   durations in seconds, dates as `YYYY-MM-DD` and instants in UTC.
5. **A state change is a named action.** Use `POST /invoices/{id}/send`, not a writable status
   field. Each state machine has an explicit table of transitions, and handlers ask the table.
6. **Every request passes through one chain:** authenticate, rate limit, validate, replay an
   idempotent retry, open a transaction, run the handler, write the audit event, then commit. A
   feature that belongs to every endpoint, such as a dry run, is built once in the chain.
7. **Changes within a version are additive.** A breaking change ships behind a dated version.

## Access and roles

8. **One function decides access.** Every handler asks the same check, in the form "may this
   person do this action on this record". No handler reads a role name or a token claim itself.
9. **One rule decides what a person can see,** and every query that returns records goes through
   it. A test drives every route as a person without access and fails on any leak.
10. **Hidden and forbidden are different answers.** A record the caller may not know about is
    404. A record they can see but may not change is 403, and the error names what is missing.
11. **Roles are granted to people and to groups.** A person's role is the highest of their own
    grants and their groups' grants. Groups are the part that Nebari can later supply.
12. **Identity and group membership come through one interface with two sources.** The local
    source reads the app's own tables and is the default. The second source reads a verified
    token from an identity provider: the person is found by issuer and subject, and their groups
    come from the token's `groups` claim. A setting chooses the source, and a mapping in
    configuration says which outside group gives which app role.
13. **Inherited roles are never copied.** When groups come from outside, the app reads them at
    each sign-in and each token refresh and does not keep its own editable copy. A person's page
    shows where each role came from.
14. **Sign-in is generic OpenID Connect.** The issuer address, client id and client secret are
    settings. A check that only one provider supports, such as Google's hosted-domain claim, is
    optional. The same code then signs in with Google today and Keycloak on Nebari later.
15. **The app verifies every token itself.** It checks the signature against the issuer's keys,
    and it checks the issuer, the audience and the expiry. It does this even behind a gateway
    that has already checked.
16. **The first admin is named in configuration.** The app does not give the role to whoever
    signs in first.
17. **An agent acts as a person.** An API token carries its owner's rights, capped by its scopes,
    and it is stored as a hash and shown once. Every request checks that the owner is still
    active.
18. **Offboarding has a stated worst case.** Write down how long a removed person keeps access
    through a session, an access token and an API token, and keep each of those short.

## Data

19. **Use Postgres.** It lets the app run on a cluster with managed backups, and Pustak shows it
    also covers search. Use SQLite only for a tool that will always run on one machine.
20. **Migrations are numbered SQL files inside the binary.** They run at startup, and each one is
    safe to run while the old version is still serving.
21. **Every security-relevant change writes an audit event in the same transaction.** The event
    names the actor, the client (web, API, command line, MCP) and the request id. The log cannot
    be edited.
22. **Things that happen after a change come from the committed record.** Webhooks, emails and
    notifications are read from a table that the change wrote in its own transaction. An
    in-memory queue may lose them.
23. **Say how many copies of the app may run.** Anything held in memory, such as rate limits,
    live-editing rooms and queues, ties the app to one copy. Record each of these in the design
    file, and keep nothing in memory that cannot be lost.
24. **Backup and restore are built and tested before real data arrives.** Files stored outside
    the database are part of the backup.
25. **Demo data comes from a seed command,** and every name in it is fictional.

## Agents

26. **The MCP server is a thin layer over the API.** It uses the same tokens, scopes, limits and
    audit log. It never accepts a browser session.
27. **Choose the agent tools by hand.** Offer a few dozen tools that match real tasks, plus one
    general tool that can call any API operation.
28. **Mutating requests accept a dry run and an idempotency key.** An agent can check a change
    before it makes it and can retry safely.

## Security and operations

29. **Settings come from the environment, and secrets come only from the environment.** The app
    refuses to start in production with a development sign-in turned on.
30. **The app fetches an address a user typed only with guards.** It refuses private and
    loopback addresses unless an administrator allows them. This covers webhooks, avatars,
    imports and embeds.
31. **A new dependency is checked before it is added.** The check covers its license, its age
    and its maintenance. AGPL is refused.
32. **The app sends no telemetry.** It calls only the services an administrator configured.
33. **`/health` answers without sign-in.** The public address of the app is a setting, and so is
    whether to trust the proxy's forwarded headers.
34. **One command runs every check,** and CI runs the same command.

## Where the sources fall short

These are the places where the rules above depart from the documents they came from.

- **The two apps do not agree with each other.** Lekha uses `/v1`, snake_case and a full error
  shape. Pustak uses `/api/v1`, camelCase and a shorter error. Their session cookies and
  cross-site guards differ too. Each choice is defensible, but two apps by one author in one week
  have two conventions. Rule 4 exists because of this.
- **Pustak has no API document.** Its API is a hand-written table inside `docs/design.md`, and
  its 18 agent tools are written by hand. Nothing checks that the table matches the server.
- **Lekha turns every API operation into an agent tool.** The API has 332 operations, and that
  is too many tools for an agent to choose from well. Rule 27 keeps the general caller and drops
  the rest.
- **Lekha's error links are dead.** Each error carries a link to `github.com/aktech/lekha`, which
  does not resolve. Error help should be served by the app itself.
- **Lekha's webhooks may call any address, including the server's own network.** The document
  defends this for self-hosted teams. On a shared cluster it lets an admin of one app reach other
  services, and the same document is strict about fetching avatars. Rule 30 makes the strict
  behaviour the default.
- **Both apps give the top role to the first person who signs in.** That is acceptable on a
  laptop and not on a public address.
- **Lekha's storage does not suit a cluster.** It keeps one SQLite file with a folder of uploads
  beside it, which means one copy of the app and a disk that must follow it.
- **Pustak keeps state in memory in several places.** Its live-editing rooms and rate limits live
  in the one process, and its event queue drops events when it is full, so a notification can be
  lost. The design says so plainly, but nothing states the consequence, which is that the app
  cannot run as two copies.
- **Lekha's sign-in is tied to Google.** It requires Google's hosted-domain claim, which a
  Keycloak token does not carry. It would need rule 14 before it could run as a Nebari pack.
- **Lekha's dry run covers only the database.** A file written to disk during a dry run stays
  there. A dry run is a promise only for what is inside the transaction.
- **The Nebari template contradicts itself on tokens.** Its auth guide says an app may decode the
  identity cookie without checking the signature, because the gateway already did. Its field
  reference says the backend cannot decode that cookie unless token forwarding is on. Any other
  pod in the cluster can also call the app without passing the gateway. Rule 15 follows from
  this.
- **OpenTrack's Nebari notes are untested.** The page says it has not been walked through on a
  cluster. Treat its steps as a plan.

## Nebari software pack

A software pack is an ordinary Kubernetes deployment that includes one `NebariApp` resource. The
nebari-operator reads it and sets up the route, the TLS certificate, the Keycloak client and the
card on the Nebari landing page. The scaffolding is small, so it is worth adding at the start.

### What to add on the first day

```
Dockerfile                  One image, runs as a non-root user.
chart/Chart.yaml            Depends on the nebari-app chart (oci://quay.io/nebari/charts).
chart/values.yaml           The app's settings, and a nebariapp: block that is off by default.
chart/templates/            deployment, service, nebariapp, _helpers, NOTES.
pack-metadata.yaml          level: experimental, the owner, nebariapp_integration.
.github/workflows/          Build the image, lint the chart, release (the template's workflows).
```

With `nebariapp.enabled: false` the chart installs as a plain Helm chart, so the app also runs
outside Nebari. Rules 14, 19, 29 and 33 already make the app fit a pack: generic sign-in,
Postgres, settings from the environment and a public health endpoint.

A starting `nebariapp:` block:

```yaml
nebariapp:
  enabled: false
  hostname: ""            # required when enabled
  service: { name: my-app, port: 80 }
  routing:
    routes: [{ pathPrefix: / }]
    tls: { enabled: true }
  auth:
    enabled: true
    provider: keycloak
    provisionClient: true
    enforceAtGateway: false
    scopes: [openid, profile, email]
  landingPage:
    enabled: true
    displayName: My App
    category: Platform
    healthCheck: { enabled: true, path: /health }
```

### Things to decide and check

- **Where sign-in is enforced.** With enforcement at the gateway, every request without a
  browser session is sent to the Keycloak login page. That breaks API tokens, the MCP endpoint
  and incoming webhooks. Set `enforceAtGateway: false` and let the app sign people in against the
  Keycloak client the operator creates. OpenTrack and Nebari Landing do the same.
- **How roles arrive.** This is the second source in rule 12. Keycloak puts group names in the
  token's `groups` claim, and the pack can ask the operator to create the groups
  (`auth.keycloakConfig.groups`). The mapping from group to app role is a chart value. Until that
  is turned on, the app's own roles apply.
- **Offboarding.** Removing a person from Keycloak stops new sign-ins, but an app session and an
  API token keep working. OpenTrack plans a one-minute access token. The app also needs a way to
  end API tokens for a person who has left.
- **The database.** Decide whether the pack brings its own Postgres or uses one the platform
  provides, and who backs it up. Dharhas raised this on 1 December and it is not settled.
- **Copies and upgrades.** If rule 23 says one copy, the deployment must replace the old pod
  before it starts the new one, and any uploaded files need a volume.
- **The namespace.** It must carry the label `nebari.dev/managed=true`, or the operator ignores
  the `NebariApp`.
- **The callback address.** The operator registers `/oauth2/callback` by default. Set
  `auth.redirectURI` to the app's own callback path, and check on a cluster that Keycloak
  accepts it.
- **Long-lived connections.** If the app streams events to the browser, check the gateway's
  timeouts on a cluster.
- **Maturity.** A pack starts as experimental. The template's release checklist lists what each
  later level needs.

Not checked on a cluster: the callback registration, the gateway timeouts and whether the
operator keeps hand-set token lifetimes. The operator is at an alpha version, so read the
template's field reference again before building the chart.
