# API Academy

An offline-first Flutter course that takes you from your first HTTP request to designing, securing, testing, and operating production APIs.

## Learning experience
- **Caveman mode** explains ideas with plain words, tiny steps, and analogies.
- **Normal mode** teaches the precise terminology, semantics, and engineering trade-offs.
- Progress, bookmarks, and mode preference are stored locally on the device.
- Lessons include JavaScript and Python examples, quick checks, and curated official references.
- The API Lab lets you compose and send HTTP requests to public/test endpoints and inspect status, headers, and response bodies. Network access is intentionally user-triggered; no arbitrary code is executed by the app.

## Curriculum
1. How the web works
2. HTTP requests and responses
3. Methods, status codes, and headers
4. JSON and data modelling
5. REST resources and endpoint design
6. JavaScript clients and Fetch
7. Python clients and FastAPI
8. Node.js and Express servers
9. MongoDB and persistence
10. Validation, errors, and pagination
11. Authentication and authorization
12. API security and OWASP risks
13. Testing, debugging, and Postman
14. OpenAPI and documentation
15. Performance, caching, and rate limits
16. Webhooks and real-time APIs
17. Deployment, Docker, and CI/CD
18. Capstone: build a production-minded API

## Build
Requires Flutter stable and Android SDK.

```bash
flutter pub get
flutter test
flutter build apk --release
```

The GitHub Actions workflow builds a release APK and uploads it as an artifact on pushes to `main`.

## Learning references
The lesson links point to primary documentation, including MDN, Node.js, Express, FastAPI, MongoDB, OWASP, OpenAPI, and Postman. Links are curated learning resources, not endorsements. API Lab requests are sent to the endpoint you enter; do not paste secrets into a public endpoint.

## Scope and safety
This is a learning companion, not a production API hosting platform. The app does not execute arbitrary JavaScript/Python snippets, store API secrets, or proxy requests through a private backend. Browser CORS rules can affect requests when the app is later ported to web; Android native networking behaves differently.
