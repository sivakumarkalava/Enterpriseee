# Part 5 — Written Question

**Q1. A platform is running around 40 Ingress objects on `ingress-nginx`, which has reached end-of-life. You need to migrate to the Kubernetes Gateway API with no downtime. Outline your approach, the order you would do things in, and what you expect to break along the way.**

### Migration Approach & Order

1. **Install Gateway API CRDs and a new controller side-by-side**
   First, I would install the standard Kubernetes Gateway API CRDs and deploy a supported controller (like Envoy Gateway, Cilium, or Traefik) in parallel with `ingress-nginx`. Keeping both controllers running at the same time ensures zero downtime while we migrate traffic gradually.

2. **Audit existing Ingress objects and annotations**
   Before translating anything, I would scan all ~40 Ingress resources for `nginx.ingress.kubernetes.io/*` annotations (custom timeouts, rate limits, URL rewrites, auth, body size limits) so we know which routes can use standard `HTTPRoute` rules and which need controller-specific policies.

3. **Create the Gateway and translate routes (`Ingress` -> `HTTPRoute`)**
   Provision a new `Gateway` resource with its own LoadBalancer IP and TLS certificates (e.g., via cert-manager). Translate the 40 Ingress objects into `HTTPRoute` resources pointing to the same backend Services—using tools like `ingress2gateway` as a starting point, then reviewing each route manually.

4. **Test and shift traffic per hostname via DNS**
   Verify each `HTTPRoute` directly against the new Gateway IP using `curl --resolve`. Once validated, lower DNS TTLs and cut over hostnames one by one (or with weighted DNS) from the old `ingress-nginx` LoadBalancer IP to the new Gateway IP, watching 4xx/5xx rates and latency before decommissioning `ingress-nginx`.

### What I Expect to Break Along the Way

* **Nginx-specific annotations:** Custom `configuration-snippet`, `rewrite-target` regex capturing groups, or `proxy-body-size` annotations do not translate 1:1 into standard `HTTPRoute` fields and often cause 404s, 413s, or wrong upstream paths if missed.
* **Path matching edge cases:** `ingress-nginx` handles regex paths and trailing slashes slightly differently from strict Gateway API `PathPrefix` matching.
* **TLS / Cert-Manager HTTP-01 challenges:** While DNS still points to the old LoadBalancer, ACME HTTP-01 challenges on the new Gateway may fail until DNS switches over (using DNS-01 challenges or copying existing TLS Secrets avoids this).
* **Client IP & header forwarding:** `X-Forwarded-For` or `X-Real-IP` behavior can differ between `ingress-nginx` and Envoy-based Gateway controllers, which can affect backend auth or IP allowlists.
