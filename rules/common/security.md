# Security

## Secrets

- Never commit a credential, token, key, or connection string — not in source,
  tests, fixtures, comments, or example files.
- Read secrets from the environment or a secret manager at the point of use.
- Never log a secret, a full auth header, or a raw request body that may carry
  one. Redact before it reaches a log line.
- A secret that has ever been committed is compromised. Rotate it; removing the
  commit is not sufficient.

## Untrusted input

Everything from outside the process is untrusted: request bodies, query strings,
headers, environment values, files, and responses from other services.

- Validate against an allowlist of what is permitted, not a denylist of what is
  not.
- Interpolate nothing into a query, command, path, or template. Use the
  parameterised form of the API.
- Resolve and confine user-supplied paths before opening them. Reject anything
  that escapes the intended directory.
- Bound every input: length, size, depth, count. Unbounded parsing is a denial of
  service.

## Output

- Encode for the context you are writing into — HTML, SQL, shell, JSON, log.
- Error responses to a caller state what to fix, never internal detail. Stack
  traces, queries, and hostnames stay in the logs.

## Authorization

Check authorization on every request, in the handler, against the acting
identity. Never trust an identifier supplied by the client to determine what that
client may see. Deny by default: a route with no explicit rule is closed.

## Cryptography

Use the platform's vetted library. Do not implement a primitive, invent a
protocol, or hand-roll a comparison. Use the cryptographic random source, not the
general-purpose one, for anything security-bearing.

## Dependencies

Pin with a lockfile and commit it. Audit before release. Prefer the standard
library over a dependency for a small amount of code — every dependency is
someone else's supply chain.

## Deserialization

Never deserialize untrusted data with a format that can construct arbitrary
objects or execute code. Use a data-only format and validate the result.
