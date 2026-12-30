# Robots header for staging and live websites

Two SEO accidents happen again and again when a team runs its websites on Kubernetes:

1. The test website is open, and Google shows it next to the real one.
2. The noindex header of the test website is copied to the live website, and the pages disappear from Google.

This Kyverno policy reports both. It only reads `Ingress` objects of [ingress-nginx](https://github.com/kubernetes/ingress-nginx) and runs in `Audit` mode, so it blocks nothing.

## The two rules

| Rule | Applies to | Reports when |
|---|---|---|
| `test-host-needs-noindex` | hosts that contain `staging` or `preview`, or start with `test.`, `dev.` or `qa.` | there is no `X-Robots-Tag: noindex` in the configuration snippet and no `auth-type` or `auth-url` annotation |
| `live-host-without-noindex` | all other hosts | the configuration snippet sends `X-Robots-Tag` with `noindex` |

## Install

```bash
kubectl apply -f https://raw.githubusercontent.com/enisazemi-ea/seo-skills/main/kyverno/ingress-robots-header/ingress-robots-header.yaml
kubectl get policyreport -A
```

## An annotation that passes

```yaml
nginx.ingress.kubernetes.io/configuration-snippet: |
  more_set_headers "X-Robots-Tag: noindex";
```

Snippets have to be allowed in the settings of ingress-nginx. If they are not allowed in your cluster, protect the test host with a password. That is the safer way anyway, because Google cannot read the page at all.

## What the policy does not see

- Headers that the application or a content delivery network sends.
- Headers from the global ConfigMap of ingress-nginx.
- A `noindex` tag in the HTML of the page.
- Other spellings, for example `x-robots-tag` in small letters.

So check the live page as well. The [free SEO check](https://enisazemi.me/tools/website-check/) reads the header and the tag of any public address.

## Do not use robots.txt for this

A test website that is only blocked in robots.txt can still appear in Google, because Google does not open the page and never sees the noindex. Background: [technical SEO](https://enisazemi.me/services/technical-seo/).

Written by [Enis Azemi](https://enisazemi.me/), freelance SEO specialist, with help from an AI assistant. The tests are in the folder `.kyverno-test`, run them with `kyverno test .`.
