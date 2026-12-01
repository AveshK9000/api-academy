import 'dart:convert';
import 'dart:math' show sin, pi;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:lottie/lottie.dart';

void main()=>runApp(const ApiAcademyApp());
class ApiAcademyApp extends StatelessWidget{
 const ApiAcademyApp({super.key});
 @override Widget build(BuildContext c)=>MaterialApp(title:'API Academy',debugShowCheckedModeBanner:false,theme:ThemeData(useMaterial3:true,colorScheme:ColorScheme.fromSeed(seedColor:const Color(0xFF8B70D6),brightness:Brightness.dark),scaffoldBackgroundColor:const Color(0xFF101018)),home:const AcademyHome());
}
enum Mode{caveman,normal}
class Lesson{
 final String id,title,subtitle,simple,technical,why,js,py,task,question,answer,explain,resource,url;
 final List<String> options;
 const Lesson(this.id,this.title,this.subtitle,this.simple,this.technical,this.why,this.js,this.py,this.task,this.question,this.options,this.answer,this.explain,this.resource,this.url);
}
class Unit{final String title,desc;final IconData icon;final List<Lesson> lessons;const Unit(this.title,this.desc,this.icon,this.lessons);}
const units=<Unit>[
 Unit('Start here','Understand what APIs are and how the web talks.',Icons.rocket_launch,[
 Lesson('api','What is an API?','The waiter between two programs','An API is like a waiter. You ask for something, it takes the request to another program, then brings the answer back.','An Application Programming Interface is a defined contract through which software components communicate. A web API commonly exposes operations and data over HTTP.','Apps use APIs for login, maps, payments, products, and connecting services.','const r = await fetch(\"https://jsonplaceholder.typicode.com/posts/1\");\nconst post = await r.json();\nconsole.log(post.title);','import requests\nr = requests.get(\"https://jsonplaceholder.typicode.com/posts/1\", timeout=10)\nr.raise_for_status()\nprint(r.json()[\"title\"])','Name one API you used today.','What does an API mainly provide?',['A contract for software to communicate','A physical cable','A programming language','A database'],'A contract for software to communicate','An API defines how one component requests capabilities or data from another.','MDN: HTTP overview','https://developer.mozilla.org/en-US/docs/Web/HTTP/Overview'),
 Lesson('client','Client and server','Who asks and who answers','Your phone is the customer. The server is the kitchen. Your phone asks; the server replies.','The client initiates a request. The server processes it and returns a response. Requests and responses contain metadata and may contain a body.','Knowing which side owns a problem makes debugging easier.','const r = await fetch(\"https://jsonplaceholder.typicode.com/users\");\nconsole.log(r.status, await r.json());','import requests\nr = requests.get(\"https://jsonplaceholder.typicode.com/users\", timeout=10)\nprint(r.status_code, r.json())','Draw client → request → server → response.','Who normally starts an HTTP request?',['Client','Server','Database','DNS'],'Client','HTTP requests are normally initiated by the client.','MDN: HTTP guides','https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides')
 ]),
 Unit('HTTP foundations','Learn the language spoken by web APIs.',Icons.swap_horiz,[
 Lesson('request','Inside a request','Method, URL, headers, body','A request is a note. It says what you want, where to send it, extra details, and sometimes the data you send.','An HTTP request contains a method, target URI, headers, and optional body. Headers carry metadata; the body carries representation data.','Missing headers or malformed JSON are common integration bugs.','await fetch(\"/api/products\",{method:\"POST\",headers:{\"Content-Type\":\"application/json\"},body:JSON.stringify({name:\"Pen\"})});','requests.post(url,json={\"name\":\"Pen\"},timeout=10)','Identify method, URL, headers, and body.','Where is JSON data commonly sent?',['Request body','DNS record','URL fragment','Status code'],'Request body','The body carries JSON; Content-Type describes its format.','MDN: HTTP messages','https://developer.mozilla.org/en-US/docs/Web/HTTP/Messages'),
 Lesson('methods','HTTP methods','GET, POST, PUT, PATCH, DELETE','GET means show me. POST means add this. PUT means replace it. PATCH means change a piece. DELETE means remove it.','GET retrieves; POST processes submitted data; PUT replaces a representation; PATCH applies partial modifications; DELETE removes a resource. Safe and idempotent are distinct properties.','Correct methods make APIs predictable and testable.','GET /api/products\nPOST /api/products\nPATCH /api/products/7\nDELETE /api/products/7','requests.get(url)\nrequests.post(url,json=data)\nrequests.patch(url+\"/7\",json=changes)\nrequests.delete(url+\"/7\")','Choose a method for view, create, change, and delete.','Which method is for partial modification?',['GET','PATCH','OPTIONS','HEAD'],'PATCH','PATCH applies partial modifications; PUT conventionally replaces a representation.','MDN: HTTP methods','https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Methods'),
 Lesson('status','Status codes','The server’s answer number','200 means okay. 404 means not found. 500 means the server had a problem.','Status classes: 1xx informational, 2xx success, 3xx redirection, 4xx client error, 5xx server error. Common codes include 200, 201, 204, 400, 401, 403, 404, 409, 429, and 500.','QA should assert status and content, not just whether a request returned.','const r=await fetch(url); if(!r.ok) throw new Error(\"HTTP \"+r.status);','r=requests.get(url,timeout=10)\nr.raise_for_status()','Explain the difference between 401 and 403.','Which status usually means not authenticated?',['200','301','401','503'],'401','401 means authentication is missing or invalid; 403 means the action is not permitted.','MDN: Status codes','https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Status'),
 Lesson('headers','Headers and content types','Metadata on a request or response','Headers are labels on your package. They tell the server what is inside and tell the client what came back.','Content-Type describes the body format, Accept advertises formats the client can process, and Authorization carries credentials. Header names are case-insensitive.','Wrong content type, missing auth, and cache directives cause real bugs.','fetch(url,{headers:{Accept:\"application/json\",Authorization:\"Bearer TOKEN\"}});','requests.get(url,headers={\"Accept\":\"application/json\"},timeout=10)','Find Accept, Content-Type, and Authorization.','What does Content-Type describe?',['Body format','Password','URL route','Response time'],'Body format','Content-Type identifies the media type of the message body.','MDN: HTTP headers','https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers')
 ]),
 Unit('Data and API design','Shape data and design consistent endpoints.',Icons.account_tree,[
 Lesson('json','JSON essentials','Objects, arrays, and values','JSON is a neat way to write data. Curly braces hold named things; square brackets hold lists.','JSON supports objects, arrays, strings, numbers, booleans, and null. It has no native date, undefined, or comment type.','Most APIs exchange JSON; understand nested data and optional fields.','const item={id:1,name:\"Mug\",tags:[\"home\"],active:true};\nconst text=JSON.stringify(item);','import json\nitem={\"id\":1,\"name\":\"Mug\",\"active\":True}\ntext=json.dumps(item)','Write a user object with id, name, email, and roles array.','Which value represents empty in JSON?',['undefined','null','NaN','None'],'null','JSON defines null; undefined and NaN are not JSON values.','MDN: JSON','https://developer.mozilla.org/en-US/docs/Learn_web_development/Core/Scripting/JSON'),
 Lesson('rest','REST resource design','Think in nouns, not random action URLs','A resource is a thing: users, orders, products. The URL points to it; the method says what to do.','REST is an architectural style, not merely JSON over HTTP. Resource-oriented APIs use identifiers, standard methods, representations, and stateless requests.','Consistent endpoints reduce client complexity.','GET /api/v1/products\nGET /api/v1/products/42\nPOST /api/v1/products\nPATCH /api/v1/products/42','GET /api/v1/products\nPOST /api/v1/products\nDELETE /api/v1/products/42','Design endpoints for customers and orders.','Which URL is resource-oriented?',['/getAllProducts','/api/products','/doFetchNow','/run'],'/api/products','The URL names the resource; the method communicates the operation.','Microsoft REST guidelines','https://github.com/microsoft/api-guidelines'),
 Lesson('pagination','Pagination and filtering','Do not send a million records at once','Ask for one page, not every record. You can also filter and sort the list.','Pagination bounds result sizes. Offset pagination uses limit/offset; cursor pagination uses an opaque continuation token and is often more stable for changing datasets.','Pagination protects server resources and makes clients faster.','const u=new URL(\"https://api.example.com/products\");\nu.searchParams.set(\"limit\",\"20\");','requests.get(url,params={\"limit\":20,\"cursor\":\"opaque\"},timeout=10)','Design a response with items and nextCursor.','Why paginate large collections?',['Limit response size and work','Hide records','Avoid HTTP','Encrypt JSON'],'Limit response size and work','Pagination bounds data transferred and processed per request.','Google AIP-158','https://google.aip.dev/158')
 ]),
 Unit('JavaScript and Node','Call APIs and build a server with JavaScript.',Icons.javascript,[
 Lesson('fetch','JavaScript Fetch','Make a request and handle failure','Fetch sends a request and waits for the answer. Check if the answer is okay before using it.','Fetch resolves to a Response. HTTP error statuses do not automatically reject; inspect response.ok/status and parse the body explicitly.','Handle loading, network errors, HTTP errors, and malformed responses separately.','async function load(id){const r=await fetch(\"/users/\"+id);if(!r.ok)throw Error(r.status);return r.json();}','import requests\nr=requests.get(url,timeout=10)\nr.raise_for_status()\nprint(r.json())','Add try/catch and show a useful error.','Does Fetch reject for HTTP 404?',['Yes, always','No; inspect response.ok','Only Android','Only JSON'],'No; inspect response.ok','Fetch normally resolves for HTTP errors; network failures reject.','MDN: Using Fetch','https://developer.mozilla.org/en-US/docs/Web/API/Fetch_API/Using_Fetch'),
 Lesson('express','Node.js and Express','Create a small HTTP server','Node runs JavaScript on a server. Express helps listen for requests and send answers.','Node.js is a JavaScript runtime with asynchronous I/O. Express maps methods and paths to handlers and composes middleware.','Understand the server side of the request-response conversation.','import express from \"express\";\nconst app=express();app.use(express.json());\napp.get(\"/health\",(req,res)=>res.json({status:\"ok\"}));','from fastapi import FastAPI\napp=FastAPI()\n@app.get(\"/health\")\ndef health(): return {\"status\":\"ok\"}','Add GET /products returning two sample products.','What is Express middleware for?',['Shared request processing','Replacing HTTP','DNS lookup','Compiling Python'],'Shared request processing','Middleware inspects requests, adds behavior, ends the cycle, or passes control onward.','Express routing','https://expressjs.com/en/guide/routing.html')
 ]),
 Unit('Python and FastAPI','Use Python as an API client and server.',Icons.code,[
 Lesson('requests','Python Requests','Timeouts, JSON, and errors','Python can ask an API questions too. Requests sends the question. Set a timeout so it does not wait forever.','Requests is a synchronous HTTP client. Use params, json, headers, timeout, and raise_for_status().','QA scripts and background jobs often call APIs from Python.','const r=await fetch(\"/todos/1\"); console.log(await r.json());','import requests\nr=requests.get(\"https://jsonplaceholder.typicode.com/todos/1\",timeout=10)\nr.raise_for_status()\nprint(r.json())','Add query parameters and an Accept header.','Why set a timeout?',['Bound waiting time','Make JSON valid','Create database','Change method'],'Bound waiting time','Timeouts prevent a client waiting indefinitely.','Requests quickstart','https://requests.readthedocs.io/en/latest/user/quickstart/'),
 Lesson('fastapi','FastAPI','Typed routes and automatic documentation','FastAPI lets Python listen for requests. You write a function; it connects it to a URL and checks incoming data.','FastAPI is an ASGI framework using type hints and Pydantic models for validation; it generates OpenAPI documentation.','Typed request models catch invalid input early.','const r=await fetch(\"http://127.0.0.1:8000/items/5\");','from fastapi import FastAPI\nfrom pydantic import BaseModel\napp=FastAPI()\nclass Item(BaseModel): name:str; price:float\n@app.post(\"/items\")\ndef create(item:Item): return item.model_dump()','Add a description field with the correct type.','What validates typed request data in FastAPI?',['Pydantic models','CSS','SQL joins','Canvas'],'Pydantic models','FastAPI integrates with Pydantic for request parsing and validation.','FastAPI tutorial','https://fastapi.tiangolo.com/tutorial/')
 ]),
 Unit('MongoDB','Persist API data and query it well.',Icons.storage,[
 Lesson('mongo','Documents and collections','A flexible document database','A database is a cupboard. MongoDB stores records as documents; a group of documents is a collection.','MongoDB is document-oriented. BSON documents live in collections. Model around access patterns; embedding and referencing have trade-offs.','Most useful APIs need persistence.','const products=db.collection(\"products\");\nawait products.insertOne({name:\"Mug\",price:12.5});','from pymongo import MongoClient\nclient=MongoClient(\"mongodb://localhost:27017\")\nclient.shop.products.insert_one({\"name\":\"Mug\",\"price\":12.5})','Decide whether order lines should be embedded or referenced.','What is a MongoDB collection?',['A group of documents','An HTTP request','A CSS file','A protocol'],'A group of documents','A collection groups documents, similar in broad purpose to a relational table.','MongoDB data modelling','https://www.mongodb.com/docs/manual/data-modeling/'),
 Lesson('indexes','CRUD and indexes','Create, read, update, delete','CRUD means make, look, change, remove. An index is like a book index: it helps find things faster.','Indexes support efficient queries but add storage and write overhead. Match indexes to measured query patterns.','Slow database queries make the whole API feel slow.','await products.createIndex({sku:1},{unique:true});','products.create_index(\"sku\",unique=True)\nitem=products.find_one({\"sku\":\"SKU-100\"})','Choose an index for frequent unique SKU lookups.','What is an index trade-off?',['Faster reads, extra storage/write work','Free writes','Encrypts documents','Removes validation'],'Faster reads, extra storage/write work','Indexes consume storage and must be maintained during writes.','MongoDB indexes','https://www.mongodb.com/docs/manual/indexes/')
 ]),
 Unit('Reliable APIs','Validation, tests, authentication, and contracts.',Icons.verified,[
 Lesson('validation','Validation and errors','Reject bad input clearly','Check incoming data. If it is wrong, explain what is wrong without exposing secrets.','Validate types, required fields, ranges, formats, and business invariants. Return stable error codes and safe messages; keep stack traces in protected logs.','Good validation prevents bad state and helps clients fix requests.','if(typeof req.body.name!==\"string\") return res.status(400).json({code:\"INVALID_NAME\"});','from pydantic import BaseModel,Field\nclass Product(BaseModel): name:str=Field(min_length=1); price:float=Field(ge=0)','Write three validation rules for a new user.','Should an API return stack traces to untrusted clients?',['Yes','No; log privately','Only 404','Only JSON'],'No; log privately','Stack traces can reveal internal paths, dependencies, and secrets.','OWASP REST cheat sheet','https://cheatsheetseries.owasp.org/cheatsheets/REST_Security_Cheat_Sheet.html'),
 Lesson('testing','API testing','Positive, negative, boundary, and contract tests','Do not test only the happy path. Try good data, bad data, missing data, edge values, and users who should not be allowed.','API testing covers functional, negative, boundary, authorization, schema, integration, performance, and resilience cases. Assert status, headers, body, and side effects.','A 200 response does not prove correct data or permissions.','if(response.status!==404) throw Error(\"Expected 404\");','def test_missing(client):\n r=client.get(\"/api/products/999\")\n assert r.status_code==404','Make a test matrix for POST /users.','Which test checks the edge of an allowed range?',['Boundary test','Load balancer','Snapshot','DNS'],'Boundary test','Boundary tests check min/max and just-inside/outside values.','Postman learning','https://learning.postman.com/'),
 Lesson('auth','Authentication and authorization','Who are you? What may you do?','Authentication checks who you are. Authorization checks what you may do. Being signed in does not mean you own every record.','Authentication establishes a principal. Authorization evaluates permission for an action/resource. Enforce it on every request and at object level.','Changing an ID must not let a user read another user’s records.','fetch(\"/api/me\",{headers:{Authorization:\"Bearer \"+token}});','headers={\"Authorization\":\"Bearer \"+token}\nrequests.get(url,headers=headers,timeout=10)','A user changes /orders/100 to /orders/101. What must server check?','What is authorization?',['What an identity may do','Creating username','Encrypting JSON','Finding IP'],'What an identity may do','Authorization checks permissions for an action or resource.','OWASP API Security','https://owasp.org/API-Security/')
 ]),
 Unit('Security and advanced','Protect, document, scale, and operate APIs.',Icons.shield,[
 Lesson('jwt','JWT and OAuth','Tokens are credentials, not magic','A token is a pass. Anyone holding it may use it. OAuth lets an app get limited access without sharing your password.','JWT is a token format with claims and a signature; signing is not encryption. OAuth 2.0 is an authorization framework. Validate signature, issuer, audience, expiry, and algorithm.','Never put secrets in tokens, URLs, source code, or logs.','fetch(url,{headers:{Authorization:\"Bearer \"+token}});','headers={\"Authorization\":f\"Bearer {token}\"}\nrequests.get(url,headers=headers,timeout=10)','Name three checks a server should perform on a JWT.','Does a signed JWT hide its payload?',['Yes','No; signing is not encryption','Only HTTPS','Only expiry'],'No; signing is not encryption','A signed JWT payload is usually readable; do not put secrets in it.','OAuth security best practice','https://datatracker.ietf.org/doc/html/rfc9700'),
 Lesson('owasp','OWASP API risks','Object access, broken auth, resource abuse','Do not trust a caller just because they know an ID. Check ownership, limit requests, and protect keys.','OWASP risks include Broken Object Level Authorization, broken authentication, property-level authorization failures, unrestricted resource consumption, and misconfiguration.','Security belongs in every endpoint.','const order=await orders.findOne({_id:req.params.id,ownerId:req.user.id});','order=await orders.find_one({\"_id\":order_id,\"owner_id\":current_user.id})','Review an endpoint that fetches a record by ID.','What is BOLA?',['Accessing an object without permission','JSON syntax error','Slow DNS','Missing index'],'Accessing an object without permission','BOLA occurs when an API fails to verify access to the requested object.','OWASP API Top 10 2023','https://owasp.org/API-Security/editions/2023/en/0x11-t10/'),
 Lesson('cors','CORS','Why browsers block cross-origin calls','The browser asks a website: may this other website read the answer? The server must allow it with headers.','CORS is a browser-enforced HTTP-header mechanism. Some requests trigger OPTIONS preflight. CORS is not authentication and does not block non-browser clients.','Configure trusted origins; do not use wildcard origins with credentials.','fetch(\"https://api.example.com/data\");','import requests\nrequests.get(\"https://api.example.com/data\",timeout=10)','Why might Python work while browser JavaScript gets a CORS error?','Is CORS authentication?',['Yes','No, browser cross-origin control','A database','An HTTP method'],'No, browser cross-origin control','CORS controls whether browsers expose cross-origin responses to scripts.','MDN CORS','https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/CORS'),
 Lesson('openapi','OpenAPI','A machine-readable API menu','OpenAPI is a detailed menu: paths, inputs, outputs, and errors.','OpenAPI describes paths, operations, parameters, bodies, responses, schemas, and security schemes.','A shared contract helps frontend, backend, QA, and partners.','paths:\\n  /products/{id}:\\n    get:\\n      responses:\\n        \"200\":\\n          description: Found','# FastAPI exposes /openapi.json and /docs','Document GET /products/{id} with 200 and 404 responses.','What does OpenAPI describe?',['An HTTP API contract','A backup','CPU instructions','A screen layout'],'An HTTP API contract','OpenAPI describes an HTTP API in a standard machine-readable format.','OpenAPI specification','https://spec.openapis.org/oas/latest.html'),
 Lesson('performance','Caching and rate limits','Stay fast without falling over','Reuse safe answers. Limit how many requests one caller can make. Do not retry forever.','Caching uses Cache-Control, ETag, and conditional requests. Rate limits often return 429. Resilience uses timeouts, bounded retries with jitter, and idempotency keys.','Production systems must behave predictably under load and failure.','const r=await fetch(url,{headers:{\"If-None-Match\":etag}});','r=requests.get(url,timeout=(3,10))','Which requests are safe to retry automatically?','Which code commonly signals rate limiting?',['201','304','429','502'],'429','429 Too Many Requests signals excessive request volume.','MDN HTTP caching','https://developer.mozilla.org/en-US/docs/Web/HTTP/Caching'),
 Lesson('webhooks','Webhooks and real time','The server calls you back','Polling is asking “anything new?” again and again. A webhook is a message sent when something happens.','Webhook receivers should verify signatures, prevent replay, respond quickly, process asynchronously, and handle duplicate deliveries idempotently. WebSockets enable bidirectional connections.','Payment and order integrations rely on reliable event delivery.','app.post(\"/hooks/pay\",verifySignature,enqueueEvent);','@app.post(\"/hooks/pay\")\\nasync def hook(request:Request): return Response(status_code=202)','How would you safely handle the same webhook twice?','Why make webhook handling idempotent?',['Providers retry and duplicates happen','JSON smaller','Avoid HTTPS','Remove auth'],'Providers retry and duplicates happen','Idempotency prevents repeated side effects when providers retry.','Stripe webhooks','https://docs.stripe.com/webhooks'),
 Lesson('deploy','Docker and CI/CD','Move from laptop to a real service','Deployment puts your API where people can reach it. Docker packs it. CI checks every change.','Production needs configuration, secrets, TLS, health checks, observability, scaling, and rollback. Containers package runtime dependencies; CI automates tests and builds.','Running locally is not the same as operating a production service.','FROM node:22-alpine\\nWORKDIR /app\\nCOPY package*.json ./\\nRUN npm ci --omit=dev\\nCOPY . .\\nCMD [\"node\",\"server.js\"]','uvicorn main:app --host 0.0.0.0 --port 8000','List environment variables and health checks for your capstone.','What is CI mainly for?',['Automated checks on changes','Store passwords in code','Replace review','Make APIs public'],'Automated checks on changes','CI runs automated tests and build checks on code changes.','Docker getting started','https://docs.docker.com/get-started/'),
 Lesson('capstone','Capstone: inventory API','Put it all together','Build a small shop backend. List products, add products, change stock, and remove products. Check who is allowed to do each thing.','Design a versioned inventory API with persistence, validation, errors, pagination, authentication, object-level authorization, OpenAPI docs, tests, logs, and deployment config.','A capstone connects client, server, database, testing, and security decisions.','GET /api/v1/products?limit=20\\nPOST /api/v1/products\\nPATCH /api/v1/products/:id\\nDELETE /api/v1/products/:id','app/\\n main.py\\n routers/products.py\\n schemas/product.py\\n security/auth.py\\n database.py','Deliver an API contract, data model, auth rules, 15 tests, and README.','What is essential before production?',['Authorization and validation','Only a logo','One happy test','No errors'],'Authorization and validation','Validate input, enforce permissions, test failures, and observe the service.','OWASP API Security','https://owasp.org/API-Security/')

 ]),
 Unit('Web internals and API styles','Understand the network and different API contracts.',Icons.public,[
 Lesson('dns-tls','DNS, HTTPS and TLS','How a URL becomes a secure connection','The internet first finds the server, then creates a protected connection before sending your API request.','DNS resolves hostnames. TCP or QUIC provides transport; TLS authenticates the server and protects confidentiality and integrity. HTTPS is HTTP over secure transport.','Certificate and DNS failures can look like API bugs.','const r=await fetch("https://example.com");','import requests\nr=requests.get("https://example.com",timeout=10)','Trace URL → DNS → connection → TLS → HTTP.','What does TLS provide?',['Encryption and server authentication','Database storage','JSON parsing','Pagination'],'Encryption and server authentication','TLS protects data in transit and authenticates the server when certificates are validated.','MDN TLS','https://developer.mozilla.org/en-US/docs/Web/Security/Transport_Layer_Security'),
 Lesson('cookies-sessions','Cookies and sessions','How a website remembers a login','A website gives your browser a small ticket. Your browser sends it back on later requests.','A session is server-side state associated with a session identifier, often stored in a cookie. Secure, HttpOnly, and SameSite flags reduce risks.','Session theft and CSRF are important web security concerns.','fetch("/api/me",{credentials:"include"});','requests.get(url,cookies={"session":"example"},timeout=10)','Explain why session cookies should be Secure and HttpOnly.','Which cookie flag blocks JavaScript access?',['HttpOnly','Path','Domain','Expires'],'HttpOnly','HttpOnly prevents scripts from reading the cookie through document.cookie.','MDN cookies','https://developer.mozilla.org/en-US/docs/Web/HTTP/Cookies'),
 Lesson('graphql','GraphQL APIs','Ask for the fields you need','GraphQL lets a client describe the shape of data it wants instead of calling many fixed endpoints.','GraphQL exposes a typed schema and query language. Queries read, mutations change state, and subscriptions can deliver updates. Add query-cost and authorization controls.','GraphQL changes client data fetching but does not remove security or performance concerns.','const query = "{ user { name email } }";','query = "{ user { name email } }"','Compare a REST endpoint with a GraphQL query for a user profile.','What defines available GraphQL operations?',['Schema','DNS','Cookie','HTTP status'],'Schema','The GraphQL schema defines types and the operations clients can request.','GraphQL docs','https://graphql.org/learn/'),
 Lesson('grpc','gRPC and protocol choices','Typed high-performance service calls','Some services use compact structured messages instead of JSON REST endpoints.','gRPC uses Protocol Buffers and HTTP/2, generated client/server stubs, and unary or streaming RPC patterns.','Choose protocols based on browser support, tooling, latency, streaming, and team needs.','// Generated gRPC client stub','// Generated Python stub from .proto','Choose REST, GraphQL, or gRPC for a public browser API.','What do Protocol Buffers define?',['Typed message schemas','Database indexes','Browser cookies','Status codes'],'Typed message schemas','Protocol Buffers define typed messages and services used by gRPC.','gRPC docs','https://grpc.io/docs/')
 ]),
 Unit('Databases and backend architecture','Build reliable server-side systems behind APIs.',Icons.storage,[
 Lesson('sql-relations','Relational databases and SQL','Tables, rows, keys and joins','A relational database stores information in tables that connect using keys.','Relational databases use tables, primary keys, foreign keys, constraints, and SQL. Joins combine related rows.','Many APIs use PostgreSQL or MySQL alongside or instead of MongoDB.','SELECT o.id,u.email FROM orders o JOIN users u ON u.id=o.user_id;','cursor.execute("SELECT id,email FROM users")','Model users and orders with a one-to-many relationship.','What does a foreign key do?',['Links a row to a referenced key','Encrypts a table','Creates an HTTP route','Caches a response'],'Links a row to a referenced key','Foreign keys enforce referential relationships between tables.','PostgreSQL tutorial','https://www.postgresql.org/docs/current/tutorial.html'),
 Lesson('transactions','Transactions and consistency','Keep multi-step changes together','If an order is created but stock is not reduced, data becomes wrong. A transaction groups steps so they succeed or fail together.','ACID transactions provide atomicity, consistency, isolation, and durability. Isolation levels trade concurrency against anomalies; distributed workflows may need sagas.','Payments, orders, inventory, and balances need careful consistency rules.','await db.transaction(async tx=>{await tx.createOrder(order);await tx.reduceStock(id,qty);});','cursor.execute("BEGIN")\ncursor.execute("UPDATE stock SET qty=qty-1 WHERE id=1")\nconnection.commit()','What should happen if the second step fails?','What does atomicity mean?',['All transaction steps commit or none do','Every query is cached','Data is public','Requests are encrypted'],'All transaction steps commit or none do','Atomicity prevents partial transaction outcomes.','PostgreSQL transactions','https://www.postgresql.org/docs/current/tutorial-transactions.html'),
 Lesson('middleware-architecture','Middleware and layered architecture','Keep routes small and responsibilities clear','Do not put the whole app in one giant function. Split the work into layers that each have one job.','A common architecture separates controllers, validation, domain services, repositories, and infrastructure. Middleware handles logging, authentication, and request IDs.','Clear boundaries improve testing, maintenance, and security review.','app.use(requestId());\napp.use(authenticate);\napp.use("/api",routes);','app.add_middleware(RequestIdMiddleware)\napp.include_router(api_router,prefix="/api")','Sketch route → service → repository → database for an order.','Where should business rules usually live?',['Domain/service layer','UI widget','HTTP header','DNS server'],'Domain/service layer','Business rules belong in application/domain logic, not scattered through transport handlers.','Azure architecture guide','https://learn.microsoft.com/en-us/azure/architecture/guide/'),
 Lesson('files-upload','File uploads and storage','Send files without exhausting the server','A file upload sends file data. Check its type and size, then store it safely.','Multipart/form-data is common. Validate content, enforce size limits, generate storage keys, and never trust client filenames or MIME headers.','File endpoints are common attack and resource-exhaustion surfaces.','const form=new FormData();form.append("file",file);','requests.post(url,files={"file":open("photo.jpg","rb")},timeout=30)','List server checks before accepting an uploaded file.','Should the server trust a client filename?',['No','Yes always','Only for images','Only on HTTPS'],'No','Client filenames can contain unsafe paths or misleading extensions.','OWASP upload guidance','https://cheatsheetseries.owasp.org/cheatsheets/File_Upload_Cheat_Sheet.html')
 ]),
 Unit('Production engineering','Design for change, failure, scale, and operations.',Icons.monitor_heart,[
 Lesson('versioning-compatibility','API versioning and compatibility','Change APIs without breaking clients','Clients do not all update on the same day. Change your API carefully so older apps keep working.','Versioning strategies include URI, header, and media-type versioning. Prefer additive compatible changes, document deprecations, and define support windows.','Mobile apps can remain installed for months; breaking changes can strand users.','GET /api/v2/products','headers={"Accept":"application/vnd.example.v2+json"}','Add a new optional response field without breaking existing clients.','Which change is usually safer?',['Adding an optional field','Renaming a required field','Removing an endpoint','Changing a field type'],'Adding an optional field','Additive optional fields are generally more backward-compatible.','Google API design guide','https://cloud.google.com/apis/design'),
 Lesson('retries-idempotency','Retries and idempotency','Recover safely when networks fail','Sometimes a request reaches the server but the reply gets lost. Retrying blindly might charge twice.','Use bounded retries with exponential backoff and jitter. Idempotency keys let servers deduplicate repeated state-changing requests.','Payments, orders, and webhooks must handle ambiguous network outcomes.','fetch("/payments",{method:"POST",headers:{"Idempotency-Key":key}});','requests.post(url,json=data,headers={"Idempotency-Key":key},timeout=10)','A payment request times out. What must be considered before retrying?','Why use an idempotency key?',['Prevent duplicate side effects','Encrypt the body','Change DNS','Speed up JSON'],'Prevent duplicate side effects','The server can recognize a repeated logical operation and return the original outcome.','Stripe idempotency','https://docs.stripe.com/api/idempotent_requests'),
 Lesson('observability','Logs, metrics and tracing','Find out what happened in production','Logs tell you events. Metrics show trends. Traces show how one request moved through services.','Observability combines structured logs, metrics, and distributed traces. Correlation IDs and trace context connect work across services.','Without observability, production debugging becomes guesswork.','console.info({requestId,status:200,durationMs:34});','logger.info("request_complete",extra={"request_id":request_id,"status":200})','What fields belong in a safe request log?','Which tool follows one request across services?',['Distributed tracing','CSS selector','Database index','Cookie'],'Distributed tracing','Distributed traces connect spans across services for one request.','OpenTelemetry docs','https://opentelemetry.io/docs/'),
 Lesson('load-testing','Load testing and capacity','Know how an API behaves under pressure','One person using an API is easy. Many people at once can expose slow queries and bottlenecks.','Load testing measures latency percentiles, throughput, error rates, and saturation. Distinguish load, stress, spike, and soak tests.','Average latency can hide slow experiences; inspect p95/p99 and error rates.','// Use a dedicated load-test tool against your staging API','// k6 or Locust can model virtual users','Design a safe load test for your own staging API.','What does p95 latency mean?',['95% of requests are at or below this latency','Average CPU','Maximum database size','5% of users'],'95% of requests are at or below this latency','The 95th percentile is the latency threshold met by 95% of observations.','k6 docs','https://grafana.com/docs/k6/latest/'),
 Lesson('queues-background-jobs','Queues and background jobs','Do slow work outside the request','If a task takes a long time, accept it quickly and do the heavy work in the background.','Message queues decouple producers and consumers. Design for retries, dead-letter queues, ordering constraints, and idempotent consumers.','Emails, image processing, reports, and payment workflows often need background jobs.','await queue.add("send-email",{userId:42});','queue.enqueue("send_email",user_id=42)','Why should a queue consumer handle duplicate messages?','Why make consumers idempotent?',['Messages may be delivered more than once','Queues encrypt everything','Jobs never fail','HTTP has no body'],'Messages may be delivered more than once','At-least-once delivery can produce duplicates; idempotent consumers prevent repeated side effects.','RabbitMQ tutorials','https://www.rabbitmq.com/tutorials'),
 Lesson('api-qa-checklist','API QA master checklist','Test the whole contract, not only the happy path','Think like a tester: send good and bad data, try wrong permissions, repeat requests, and check what changed.','A mature API test strategy includes schema, functional, boundary, authorization, injection, rate-limit, concurrency, resilience, compatibility, and observability checks.','This bridges API learning and professional QA.','// Assert status, headers, schema, data, and side effects','// Include negative, boundary, auth and regression cases','Create a 12-case test matrix for POST /orders.','What is a critical authorization test?',['Try accessing another user’s object','Only test the homepage','Check button color','Skip invalid IDs'],'Try accessing another user’s object','Object-level authorization failures are a major API risk.','OWASP API Top 10','https://owasp.org/API-Security/editions/2023/en/0x11-t10/')
 ])

];

class AcademyHome extends StatefulWidget{const AcademyHome({super.key});@override State<AcademyHome> createState()=>_AcademyHomeState();}
class _AcademyHomeState extends State<AcademyHome>{
 int tab=0;Mode mode=Mode.caveman;Set<String> done={},saved={};bool ready=false;String search='';
 int get total=>units.fold(0,(n,u)=>n+u.lessons.length);
 @override void initState(){super.initState();load();}
 Future<void> load()async{final p=await SharedPreferences.getInstance();if(!mounted)return;setState(() { done=p.getStringList('done')?.toSet()??{}; saved=p.getStringList('saved')?.toSet()??{}; mode=Mode.caveman; ready=true; });}
 Future<void> persist()async{final p=await SharedPreferences.getInstance();await p.setStringList('done',done.toList());await p.setStringList('saved',saved.toList());}
 void mark(String id){setState(()=>done.contains(id)?done.remove(id):done.add(id));persist();}
 void bookmark(String id){setState(()=>saved.contains(id)?saved.remove(id):saved.add(id));persist();}
 void open(Lesson l){
 final all=units.expand((u)=>u.lessons).toList(); final i=all.indexWhere((x)=>x.id==l.id);
 Navigator.push(context,MaterialPageRoute(builder:(_)=>LessonPage(lesson:l,mode:mode,completed:done.contains(l.id),bookmarked:saved.contains(l.id),previous:i>0?all[i-1]:null,next:i>=0&&i<all.length-1?all[i+1]:null,onOpen:open,onDone:()=>mark(l.id),onBookmark:()=>bookmark(l.id),onMode:(v){setState(()=>mode=Mode.caveman);})));
}
 @override Widget build(BuildContext c){final pages=[home(),course(),const LabPage(),savedPage()];return Scaffold(appBar:AppBar(title:const Text('API Academy',style:TextStyle(fontWeight:FontWeight.w800)),actions:[Padding(padding:const EdgeInsets.only(right:16),child:Center(child:Text((done.length*100~/total).toString()+'% done')))]),body:!ready?const Center(child:CircularProgressIndicator()):IndexedStack(index:tab,children:pages),bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:const[NavigationDestination(icon:Icon(Icons.home_outlined),label:'Home'),NavigationDestination(icon:Icon(Icons.menu_book_outlined),label:'Learn'),NavigationDestination(icon:Icon(Icons.science_outlined),label:'API Lab'),NavigationDestination(icon:Icon(Icons.bookmark_outline),label:'Saved')]));}
 Lesson get resumeLesson=>units.expand((u)=>u.lessons).firstWhere((l)=>!done.contains(l.id),orElse:()=>units.first.lessons.first);
 Widget home()=>ListView(padding:const EdgeInsets.all(18),children:[
 Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF49357F),Color(0xFF202B50)]),borderRadius:BorderRadius.circular(24)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('FROM ZERO TO API BUILDER',style:TextStyle(letterSpacing:1.2,fontSize:11,color:Color(0xFFD8CEFF))),const SizedBox(height:12),const Text('Your API journey',style:TextStyle(fontSize:28,fontWeight:FontWeight.w800)),const SizedBox(height:8),const Text('Learn how apps talk, build services, and test them like an engineer.',style:TextStyle(color:Colors.white70)),const SizedBox(height:18),ClipRRect(borderRadius:BorderRadius.circular(12),child:LinearProgressIndicator(value:done.length/total,minHeight:8)),const SizedBox(height:8),Text(done.length.toString()+' of '+total.toString()+' lessons completed')])),
 Card(child:ListTile(leading:const Icon(Icons.play_circle_fill),title:const Text('Continue where you left off'),subtitle:Text(resumeLesson.title+' • '+resumeLesson.subtitle),trailing:const Icon(Icons.arrow_forward),onTap:()=>open(resumeLesson))),const SizedBox(height:20),const Text('Learn with Byte',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),const SizedBox(height:10),Card(child:ListTile(leading:const ByteAvatar(mood:ByteMood.happy,size:58),title:const Text('Byte — your learning buddy'),subtitle:const Text('Tiny explanations. Everyday examples. No confusing jargon.'),trailing:const Icon(Icons.chevron_right),onTap:()=>open(resumeLesson))),const SizedBox(height:22),Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[const Text('Learning path',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),TextButton(onPressed:()=>setState(()=>tab=1),child:const Text('See all'))]),...units.take(4).map(unitTile),Card(child:ListTile(leading:const CircleAvatar(child:Icon(Icons.science)),title:const Text('Try a real API request'),subtitle:const Text('Build a request and inspect its response.'),trailing:const Icon(Icons.chevron_right),onTap:()=>setState(()=>tab=2))),const SizedBox(height:8),const Text('Study tip: read a lesson, run its example, then test a failure case.',style:TextStyle(color:Colors.white60)),const SizedBox(height:14),const Text('Video lessons',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),Card(child:ListTile(leading:const Icon(Icons.play_circle_fill,color:Color(0xFFD0BCFF)),title:const Text('Build a CRUD API with Node, Express and MongoDB'),subtitle:const Text('freeCodeCamp • guided project video'),trailing:const Icon(Icons.open_in_new),onTap:()=>launchUrl(Uri.parse('https://www.youtube.com/watch?v=_7UQPve99r4'),mode:LaunchMode.externalApplication))),Card(child:ListTile(leading:const Icon(Icons.play_circle_fill,color:Color(0xFFD0BCFF)),title:const Text('Backend development with Node, Express and MongoDB'),subtitle:const Text('freeCodeCamp • beginner video course'),trailing:const Icon(Icons.open_in_new),onTap:()=>launchUrl(Uri.parse('https://www.youtube.com/watch?v=KOutPbKc9UM'),mode:LaunchMode.externalApplication))),const SizedBox(height:18),const Text('Your guide',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),const Card(child:ListTile(leading:ByteAvatar(mood:ByteMood.happy,size:54),title:Text('Byte is ready to teach'),subtitle:Text('He makes tricky API ideas feel simple.')))]);
 Widget modeCard(String title,String desc,Mode value,IconData icon){final active=mode==value;return InkWell(onTap:(){setState(()=>mode=value);persist();},borderRadius:BorderRadius.circular(18),child:Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:active?const Color(0xFF342C50):const Color(0xFF1B1B27),borderRadius:BorderRadius.circular(18),border:Border.all(color:active?const Color(0xFFB69CFF):const Color(0xFF30303E))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon),const SizedBox(height:8),Text(title,style:const TextStyle(fontWeight:FontWeight.bold)),const SizedBox(height:4),Text(desc,style:const TextStyle(fontSize:11,color:Colors.white60)),if(active)const Text('SELECTED',style:TextStyle(fontSize:10,color:Color(0xFFD0BCFF)))])));}
 Widget unitTile(Unit u)=>Card(child:ListTile(leading:CircleAvatar(child:Icon(u.icon)),title:Text(u.title),subtitle:Text(u.lessons.length.toString()+' lessons • '+u.lessons.where((l)=>done.contains(l.id)).length.toString()+' completed'),trailing:const Icon(Icons.chevron_right),onTap:()=>setState(()=>tab=1)));
 Widget course(){final q=search.toLowerCase().trim();final list=units.map((u)=>Unit(u.title,u.desc,u.icon,u.lessons.where((l)=>q.isEmpty||l.title.toLowerCase().contains(q)||u.title.toLowerCase().contains(q)||l.subtitle.toLowerCase().contains(q)).toList())).where((u)=>u.lessons.isNotEmpty).toList();return ListView(padding:const EdgeInsets.all(18),children:[const Text('The curriculum',style:TextStyle(fontSize:26,fontWeight:FontWeight.w800)),const SizedBox(height:6),const Text('Follow the path or jump to a topic.',style:TextStyle(color:Colors.white60)),const SizedBox(height:14),TextField(decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Search lessons',filled:true,border:OutlineInputBorder()),onChanged:(v)=>setState(()=>search=v)),const SizedBox(height:12),...list.map((u)=>ExpansionTile(initiallyExpanded:q.isNotEmpty,leading:CircleAvatar(child:Icon(u.icon)),title:Text(u.title),subtitle:Text(u.lessons.where((l)=>done.contains(l.id)).length.toString()+'/'+u.lessons.length.toString()+' complete • '+u.desc),children:u.lessons.map((l)=>ListTile(contentPadding:const EdgeInsets.only(left:70),leading:Icon(done.contains(l.id)?Icons.check_circle:Icons.play_circle_outline),title:Text(l.title),subtitle:Text(l.subtitle),onTap:()=>open(l))).toList()))]);}
 Widget savedPage(){final list=units.expand((u)=>u.lessons).where((l)=>saved.contains(l.id)).toList();return ListView(padding:const EdgeInsets.all(18),children:[const Text('Saved lessons',style:TextStyle(fontSize:26,fontWeight:FontWeight.w800)),Text(list.length.toString()+' bookmarked • '+done.length.toString()+' completed',style:const TextStyle(color:Colors.white60)),const SizedBox(height:12),if(list.isEmpty)const Card(child:Padding(padding:EdgeInsets.all(20),child:Text('No bookmarks yet. Save a lesson using the bookmark icon.'))),...list.map((l)=>Card(child:ListTile(title:Text(l.title),subtitle:Text(l.subtitle),onTap:()=>open(l))))]);}
}

class LessonPage extends StatefulWidget{
 final Lesson lesson;final Mode mode;final bool completed,bookmarked;final Lesson? previous,next;final ValueChanged<Lesson> onOpen;final VoidCallback onDone,onBookmark;final ValueChanged<Mode> onMode;
 const LessonPage({super.key,required this.lesson,required this.mode,required this.completed,required this.bookmarked,required this.previous,required this.next,required this.onOpen,required this.onDone,required this.onBookmark,required this.onMode});
 @override State<LessonPage> createState()=>_LessonPageState();
}
class _LessonPageState extends State<LessonPage>{
 late Mode mode=widget.mode;late bool completed=widget.completed,bookmarked=widget.bookmarked;String? selected;bool checked=false;
 @override Widget build(BuildContext c){
  final l=widget.lesson;
  return Scaffold(
   appBar:AppBar(
    title:const Text('Classroom',style:TextStyle(fontWeight:FontWeight.w800)),
    actions:[IconButton(tooltip:bookmarked?'Remove bookmark':'Save lesson',onPressed:(){setState(()=>bookmarked=!bookmarked);widget.onBookmark();},icon:Icon(bookmarked?Icons.bookmark:Icons.bookmark_border))],
   ),
   body:SafeArea(child:ListView(
    padding:const EdgeInsets.fromLTRB(16,8,16,24),
    children:[
     Row(children:[
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
       Text(l.title,style:const TextStyle(fontSize:25,fontWeight:FontWeight.w900)),
       const SizedBox(height:3),
       Text(l.subtitle,style:const TextStyle(color:Colors.white60)),
      ])),
      if(completed)const Icon(Icons.check_circle,color:Color(0xFF6BD6C4)),
     ]),
     const SizedBox(height:16),
     _LessonAnimationStage(lesson:l),
     const SizedBox(height:18),
     Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[const Icon(Icons.lightbulb_outline,color:Color(0xFFD0BCFF)),const SizedBox(width:8),const Text('THE BIG IDEA',style:TextStyle(fontWeight:FontWeight.w900,letterSpacing:.8,color:Color(0xFFD0BCFF)))]),
      const SizedBox(height:8),Text(l.simple,style:const TextStyle(height:1.55,fontSize:15)),
     ]))),
     const SizedBox(height:8),
     Card(child:ExpansionTile(
      leading:const Icon(Icons.code,color:Color(0xFFD0BCFF)),
      title:const Text('Technical notes'),
      subtitle:const Text('Optional details and code examples'),
      children:[Padding(padding:const EdgeInsets.fromLTRB(16,0,16,16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
       Text(l.technical,style:const TextStyle(height:1.5)),
       const SizedBox(height:12),code('JavaScript',l.js),code('Python',l.py),
       TextButton.icon(onPressed:()=>launchUrl(Uri.parse(l.url),mode:LaunchMode.externalApplication),icon:const Icon(Icons.open_in_new),label:Text(l.resource)),
      ]))],
     )),
     const SizedBox(height:16),
     Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[const Icon(Icons.quiz_outlined,color:Color(0xFFD0BCFF)),const SizedBox(width:8),const Text('BYTE’S QUICK CHECK',style:TextStyle(fontWeight:FontWeight.w900,letterSpacing:.7,color:Color(0xFFD0BCFF)))]),
      const SizedBox(height:10),Text(l.question,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:17)),
      const SizedBox(height:8),
      ...l.options.map((a)=>RadioListTile<String>(contentPadding:EdgeInsets.zero,dense:true,value:a,groupValue:selected,onChanged:checked?null:(v)=>setState(()=>selected=v),title:Text(a))),
      SizedBox(width:double.infinity,child:FilledButton(onPressed:selected==null||checked?null:()=>setState(()=>checked=true),child:const Text('Check answer'))),
      if(checked)Container(width:double.infinity,margin:const EdgeInsets.only(top:10),padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:(selected==l.answer?Colors.green:Colors.deepOrange).withOpacity(.12),borderRadius:BorderRadius.circular(14)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
       Row(children:[ByteAvatar(mood:selected==l.answer?ByteMood.happy:ByteMood.thinking,size:44),const SizedBox(width:10),Expanded(child:Text(selected==l.answer?'You got it! High five!':'Good try! Let’s learn from it.',style:const TextStyle(fontWeight:FontWeight.bold)))]),
       const SizedBox(height:8),Text(selected==l.answer?l.explain:'The correct answer is: ${l.answer}. ${l.explain}'),
       if(selected!=l.answer)TextButton(onPressed:()=>setState((){selected=null;checked=false;}),child:const Text('Try again')),
      ])),
     ]))),
     const SizedBox(height:16),
     FilledButton.icon(onPressed:(){setState(()=>completed=!completed);widget.onDone();},icon:Icon(completed?Icons.check_circle:Icons.check),label:Text(completed?'Lesson completed':'Complete lesson')),
     const SizedBox(height:10),
     Row(children:[
      Expanded(child:OutlinedButton.icon(onPressed:widget.previous==null?null:()=>widget.onOpen(widget.previous!),icon:const Icon(Icons.chevron_left),label:const Text('Previous'))),
      const SizedBox(width:10),
      Expanded(child:FilledButton.icon(onPressed:widget.next==null?null:(){if(!completed){setState(()=>completed=true);widget.onDone();}widget.onOpen(widget.next!);},icon:const Icon(Icons.arrow_forward),label:Text(widget.next==null?'Course complete':'Next lesson'))),
     ]),
    ],
   )),
  );
 }

 Widget helpPanel(Lesson l){
  final hint=switch(l.id){
   'api'=>'Think restaurant: app is customer, API is waiter, service is kitchen.',
   'client'=>'The client is the side that sends the first request.',
   'request'=>'Read it in order: method, URL, headers, then optional body.',
   'methods'=>'Ask: read, create, replace, partially change, or delete?',
   'status'=>'First digit: 2 success, 4 request/client issue, 5 server issue.',
   'headers'=>'Content-Type describes what you send; Accept describes what you can receive.',
   'json'=>'Curly braces are objects; square brackets are arrays. JSON strings use double quotes.',
   'rest'=>'Name the resource in the URL; let the method express the action.',
   'pagination'=>'Ask for a page and a pointer to the next page, not every record.',
   'fetch'=>'Fetch can resolve on 404. Check response.ok before treating it as success.',
   'express'=>'A route matches method plus path; middleware adds shared request processing.',
   'requests'=>'Set a timeout, inspect status, then parse the response.',
   'fastapi'=>'Define a Pydantic model, then use it as the route body type.',
   'mongo'=>'A document is one record; a collection groups related documents.',
   'indexes'=>'Choose indexes based on the fields your real queries filter and sort by.',
   'validation'=>'List required fields, types, ranges, and business rules first.',
   'testing'=>'Cover happy path, invalid input, missing record, permissions, and boundaries.',
   'auth'=>'Authentication identifies the caller; authorization checks access to this exact record.',
   'jwt'=>'A signature proves integrity, not secrecy. Verify signature, issuer, audience, and expiry.',
   'owasp'=>'Try changing the record ID as another user. The server must still verify ownership.',
   'cors'=>'CORS is enforced by browsers; it is not authentication.',
   'openapi'=>'Document inputs, success responses, error responses, and schemas for each operation.',
   'performance'=>'Measure first. Add caching and indexes only where the access pattern needs them.',
   'webhooks'=>'Assume events can repeat. Verify signatures and make processing idempotent.',
   'deploy'=>'Check configuration, secrets, health checks, logs, monitoring, and rollback.',
   _=>'Break the problem into input, processing, output, and failure cases.'
  };
  return Card(child:ExpansionTile(leading:const Icon(Icons.support_agent,color:Color(0xFFD0BCFF)),title:const Text('Stuck? Step-by-step help'),subtitle:const Text('Hints, troubleshooting and common mistakes'),children:[Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('HINT',style:TextStyle(color:Color(0xFFD0BCFF),fontWeight:FontWeight.bold)),const SizedBox(height:5),Text(hint),const SizedBox(height:12),const Text('IF YOU ARE STILL STUCK',style:TextStyle(color:Color(0xFFD0BCFF),fontWeight:FontWeight.bold)),const SizedBox(height:5),const Text('1. Explain the problem in one sentence.\n2. Identify input and expected output.\n3. Test the smallest example.\n4. Inspect status code and response body.\n5. Change one thing at a time.'),const SizedBox(height:12),const Text('COMMON MISTAKE',style:TextStyle(color:Color(0xFFD0BCFF),fontWeight:FontWeight.bold)),const SizedBox(height:5),const Text('Do not trust a green success message alone. Verify the response data and permissions.')]))]));
 }

 Widget section(String title,String text,IconData icon)=>Card(margin:const EdgeInsets.only(bottom:12),child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Icon(icon,size:18,color:const Color(0xFFD0BCFF)),const SizedBox(width:8),Text(title,style:const TextStyle(fontSize:11,color:Color(0xFFD0BCFF),fontWeight:FontWeight.bold))]),const SizedBox(height:9),Text(text,style:const TextStyle(height:1.5))])));
 Widget code(String title,String value){
  return Card(margin:const EdgeInsets.only(bottom:12),child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Text(title,style:const TextStyle(fontWeight:FontWeight.bold)),
   const SizedBox(height:8),
   SelectableText(value,style:const TextStyle(fontFamily:'monospace',fontSize:12.5,height:1.5,color:Color(0xFFE0D7FF)))
  ])));
 }
}


class _LessonAnimationStage extends StatefulWidget{
 final Lesson lesson;
 const _LessonAnimationStage({required this.lesson});
 @override State<_LessonAnimationStage> createState()=>_LessonAnimationStageState();
}
class _LessonAnimationStageState extends State<_LessonAnimationStage> with SingleTickerProviderStateMixin{
 late final AnimationController _animation=AnimationController(vsync:this);
 @override void dispose(){_animation.dispose();super.dispose();}
 @override Widget build(BuildContext context){
  final path='assets/animations/${widget.lesson.id}.json';
  return Container(
   decoration:BoxDecoration(color:const Color(0xFF201B31),borderRadius:BorderRadius.circular(24),border:Border.all(color:const Color(0xFF51436F))),
   clipBehavior:Clip.antiAlias,
   child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    Padding(padding:const EdgeInsets.fromLTRB(16,14,16,8),child:Row(children:[
     const Icon(Icons.auto_awesome,color:Color(0xFFFFD166),size:18),const SizedBox(width:8),
     const Expanded(child:Text('BYTE’S CLASSROOM',style:TextStyle(fontSize:11,letterSpacing:1.1,fontWeight:FontWeight.w900,color:Color(0xFFD0BCFF)))),
     const Text('ANIMATED LESSON',style:TextStyle(fontSize:9,letterSpacing:.7,color:Colors.white54)),
    ])),
    AspectRatio(aspectRatio:16/10,child:Stack(fit:StackFit.expand,children:[
     Lottie.asset(path,controller:_animation,fit:BoxFit.contain,repeat:true,
      onLoaded:(composition){_animation.duration=composition.duration;_animation.repeat();},
      errorBuilder:(context,error,stack)=>Padding(padding:const EdgeInsets.all(8),child:AnimatedLessonScene(lessonId:widget.lesson.id,title:widget.lesson.title))),
     Positioned(left:12,bottom:12,child:DecoratedBox(decoration:BoxDecoration(color:Colors.black.withOpacity(.62),borderRadius:BorderRadius.circular(12)),child:Padding(padding:const EdgeInsets.symmetric(horizontal:11,vertical:7),child:Text(widget.lesson.simple,maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:11,color:Colors.white,fontWeight:FontWeight.w600))))),
    ])),
    Padding(padding:const EdgeInsets.fromLTRB(16,10,16,15),child:Row(children:[
     const ByteAvatar(mood:ByteMood.happy,size:38),const SizedBox(width:10),
     Expanded(child:Text('Byte is teaching: ${widget.lesson.title}',style:const TextStyle(fontWeight:FontWeight.w700))),
     const Icon(Icons.closed_caption,color:Color(0xFF78DCCB)),
    ])),
   ]),
  );
 }
}

class ByteTeacher extends StatefulWidget {
  final String lessonId;
  const ByteTeacher({super.key, required this.lessonId});
  @override State<ByteTeacher> createState() => _ByteTeacherState();
}

class _ByteTeacherState extends State<ByteTeacher> {
  final AudioPlayer _player = AudioPlayer();
  bool _speaking = false;
  bool _loading = false;
  String? _error;

  static const Map<String, String> _scripts = {
    'api': "Hey, welcome! I'm Byte. Let's make APIs easy. Imagine you are at a restaurant. You are hungry, but you cannot walk into the kitchen and shout at the chef. You tell the waiter what you want. The waiter carries your request to the kitchen, then brings the food back. An API is like that waiter. Your app asks for something, the API carries the request, and the other program sends an answer. Your app is the customer. The server is the kitchen. The API is the waiter. That's the big idea!",
    'client': "Okay, meet the two main characters. The client is the one asking. Your phone app is usually the client. The server is the one answering. Think of ordering food. You are the client. The restaurant is the server. You place an order, the restaurant prepares it, and sends an answer back. Remember: client asks first, server responds.",
    'methods': "Let's use a shop. GET means, show me the toy. POST means, add a new toy to the shop. PUT means, replace the whole toy description. PATCH means, change just one part, like its colour. DELETE means, remove the toy. Five actions, five useful verbs. Don't memorise blindly. Ask yourself: am I reading, creating, replacing, changing a piece, or deleting?",
    'json': "JSON is just a tidy way to pack information so computers can understand it. Imagine a lunch box with labelled compartments. One space says name, another says price, another says available. Curly braces hold one labelled thing. Square brackets hold a list of things. A product could have a name, a price, and a list of colours. That's JSON: organised information in a predictable shape.",
    'auth': "Imagine a building with a security guard. Authentication is the guard asking, who are you? You show your ID. Authorization is the guard asking, are you allowed into this room? Having an ID does not mean you can enter every room. APIs work the same way. First identify the user, then check what that user is allowed to do. And never trust an ID just because the app sent it.",
    'testing': "Byte testing time! Imagine a vending machine. First, put in the right money and choose a snack. That's the happy path. Then try too little money. Try pressing a button that does not exist. Try choosing the last snack when the machine is empty. Good API testing checks normal use, wrong input, missing things, edge cases, and permissions. A green success code is not enough. Check that the answer is actually correct!"
  };

  String get _script => _scripts[widget.lessonId] ?? "Hey, I'm Byte! Let's break this idea into small pieces. Start with the simple explanation below, then try the example. No need to memorise everything at once. Understand what goes in, what happens, and what comes out.";

  @override void initState() {
    super.initState();
    _player.onPlayerStateChanged.listen((state) {
      if (mounted) setState(() => _speaking = state == PlayerState.playing);
    });
  }

  Future<void> _play() async {
    if (_loading) return;
    if (_speaking) {
      await _player.pause();
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      await _player.stop();
      await _player.play(AssetSource('voices/${widget.lessonId}.mp3'));
    } catch (_) {
      if (mounted) setState(() => _error = 'Voice narration is not bundled for this lesson yet.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF29213F), Color(0xFF171C30)]),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          AnimatedScale(
            scale: _speaking ? 1.08 : 1,
            duration: const Duration(milliseconds: 260),
            child: Container(
              width: 82, height: 82,
              decoration: BoxDecoration(color: const Color(0xFF514071), borderRadius: BorderRadius.circular(26), border: Border.all(color: const Color(0xFFD0BCFF), width: 2)),
              alignment: Alignment.center,
              child: ByteAvatar(mood:_speaking?ByteMood.talking:ByteMood.happy,size:74),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('BYTE', style: TextStyle(color: Color(0xFFD0BCFF), fontWeight: FontWeight.w900, letterSpacing: 1.4)),
            const SizedBox(height: 4),
            Text(_speaking ? 'Explaining it to you…' : 'Your friendly learning buddy', style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text('Simple logic • everyday analogies', style: TextStyle(fontSize: 11, color: Colors.white60)),
          ])),
        ]),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: const Color(0xFF11111B), borderRadius: BorderRadius.circular(16)),
          child: Text(_script, style: const TextStyle(height: 1.5)),
        ),
        const SizedBox(height: 12),
        Row(children: [
          FilledButton.icon(
            onPressed: _loading ? null : _play,
            icon: _loading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : Icon(_speaking ? Icons.pause : Icons.volume_up),
            label: Text(_loading ? 'Loading voice…' : _speaking ? 'Pause Byte' : 'Listen to Byte'),
          ),
          const SizedBox(width: 8),
          IconButton(tooltip: 'Replay narration', onPressed: _loading ? null : () async { await _player.stop(); await _play(); }, icon: const Icon(Icons.replay)),
        ]),
        if (_error != null) Text(_error!, style: const TextStyle(color: Colors.orangeAccent, fontSize: 12)),
        const Text('Voice is included in the app and plays offline.', style: TextStyle(color: Colors.white54, fontSize: 11)),
      ]),
    ),
  );
}


enum ByteMood { happy, talking, thinking, cheering }
class ByteAvatar extends StatelessWidget {
 final ByteMood mood; final double size;
 const ByteAvatar({super.key,required this.mood,this.size=76});
 @override Widget build(BuildContext context)=>SizedBox(width:size,height:size,child:CustomPaint(painter:_BytePainter(mood)));
}
class _BytePainter extends CustomPainter {
 final ByteMood mood; const _BytePainter(this.mood);
 @override void paint(Canvas canvas,Size size){
  final scale=size.width/100; canvas.save();canvas.scale(scale);
  final p=Paint()..isAntiAlias=true;
  p.color=const Color(0xFF3B2B24);canvas.drawOval(const Rect.fromLTWH(13,12,74,78),p);
  p.color=const Color(0xFFB87945);canvas.drawOval(const Rect.fromLTWH(19,10,62,72),p);
  p.color=const Color(0xFF4B2D24);canvas.drawArc(const Rect.fromLTWH(17,4,66,43),3.14,3.14,false,p..style=PaintingStyle.stroke..strokeWidth=9);
  p.style=PaintingStyle.fill;p.color=const Color(0xFF2B211E);canvas.drawCircle(const Offset(39,43),4,p);canvas.drawCircle(const Offset(61,43),4,p);
  p.color=const Color(0xFF3D2922);canvas.drawArc(const Rect.fromLTWH(37,48,26,17),0,3.14,false,p..style=PaintingStyle.stroke..strokeWidth=3);
  p.style=PaintingStyle.fill;p.color=const Color(0xFF6D3F2B);canvas.drawOval(const Rect.fromLTWH(25,55,50,25),p);
  p.color=const Color(0xFFFFD166);canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(35,72,30,10),const Radius.circular(4)),p);
  p.color=const Color(0xFF6BD6C4);canvas.drawCircle(const Offset(76,22),7,p);
  if(mood==ByteMood.happy||mood==ByteMood.cheering){p.color=const Color(0xFFFFD166);canvas.drawCircle(const Offset(80,14),3,p);}
  canvas.restore();
 }
 @override bool shouldRepaint(covariant _BytePainter old)=>old.mood!=mood;
}


class RestaurantStoryAnimation extends StatefulWidget {
  const RestaurantStoryAnimation({super.key});
  @override State<RestaurantStoryAnimation> createState()=>_RestaurantStoryAnimationState();
}
class _RestaurantStoryAnimationState extends State<RestaurantStoryAnimation> with SingleTickerProviderStateMixin {
  late final AnimationController _controller=AnimationController(vsync:this,duration:const Duration(seconds:12))..repeat();
  @override void dispose(){_controller.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Card(
    clipBehavior:Clip.antiAlias,
    child:Padding(padding:const EdgeInsets.fromLTRB(12,14,12,12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('BYTE’S LITTLE RESTAURANT',style:TextStyle(fontSize:11,letterSpacing:1.2,fontWeight:FontWeight.w900,color:Color(0xFFD0BCFF))),
      const SizedBox(height:4),
      const Text('Watch your request travel to the kitchen',style:TextStyle(fontSize:13,color:Colors.white70)),
      const SizedBox(height:10),
      AnimatedBuilder(animation:_controller,builder:(context,_)=>CustomPaint(
        size:const Size(double.infinity,250),
        painter:_RestaurantStoryPainter(_controller.value),
      )),
      const SizedBox(height:10),
      const Wrap(spacing:8,runSpacing:8,children:[
        _StoryLegend(color:Color(0xFF78DCCB),label:'YOU • customer'),
        _StoryLegend(color:Color(0xFFFFC66D),label:'API • waiter'),
        _StoryLegend(color:Color(0xFFB9A3FF),label:'SERVER • chef'),
      ]),
      const SizedBox(height:8),
      const Text('The waiter carries your order to the chef, then brings the answer back. That waiter is the API!',style:TextStyle(height:1.4,fontWeight:FontWeight.w600)),
    ])),
  );
}
class _StoryLegend extends StatelessWidget {
 final Color color;final String label;
 const _StoryLegend({required this.color,required this.label});
 @override Widget build(BuildContext context)=>Row(mainAxisSize:MainAxisSize.min,children:[Container(width:8,height:8,decoration:BoxDecoration(color:color,shape:BoxShape.circle)),const SizedBox(width:5),Text(label,style:const TextStyle(fontSize:10,color:Colors.white70))]);
}
class _RestaurantStoryPainter extends CustomPainter {
 final double t;_RestaurantStoryPainter(this.t);
 double mix(double a,double b,double v)=>a+(b-a)*v;
 static const ink=Color(0xFF29233A),cream=Color(0xFFFFE8C7),teal=Color(0xFF78DCCB),gold=Color(0xFFFFC66D),violet=Color(0xFFB9A3FF);
 final Paint p=Paint()..isAntiAlias=true;
 void fill(Canvas c,Color color){p..color=color..style=PaintingStyle.fill..strokeWidth=1;c.drawPath(Path(),p);}
 void rr(Canvas c,Rect r,double radius,Color color){p..color=color..style=PaintingStyle.fill;c.drawRRect(RRect.fromRectAndRadius(r,Radius.circular(radius)),p);}
 void circle(Canvas c,double x,double y,double r,Color color){p..color=color..style=PaintingStyle.fill;c.drawCircle(Offset(x,y),r,p);}
 void line(Canvas c,Offset a,Offset b,Color color,double width){p..color=color..style=PaintingStyle.stroke..strokeWidth=width..strokeCap=StrokeCap.round;c.drawLine(a,b,p);p.style=PaintingStyle.fill;}
 void txt(Canvas c,String s,double x,double y,double size,Color color,{bool bold=false}){final tp=TextPainter(text:TextSpan(text:s,style:TextStyle(color:color,fontSize:size,fontWeight:bold?FontWeight.w800:FontWeight.w600)),textDirection:TextDirection.ltr)..layout(maxWidth:120);tp.paint(c,Offset(x,y));}
 void person(Canvas c,double x,double floor,Color shirt,String role,{bool chef=false,bool happy=true,double wave=0}){
   c.save();c.translate(x,floor);
   // soft shadow and body
   circle(c,0,0,19,Colors.black.withOpacity(.12));
   rr(c,Rect.fromLTWH(-17,-48,34,43),12,shirt);
   rr(c,Rect.fromLTWH(-8,-48,16,24),5,cream.withOpacity(.8));
   // arms
   line(c,const Offset(-13,-40),Offset(-25,-23),shirt,7);
   line(c,const Offset(13,-40),Offset(24+wave,-31-wave.abs()),shirt,7);
   // legs and shoes
   line(c,const Offset(-8,-8),const Offset(-10,0),ink,7);line(c,const Offset(8,-8),const Offset(10,0),ink,7);
   rr(c,Rect.fromLTWH(-17,-3,13,6),3,ink);rr(c,Rect.fromLTWH(5,-3,13,6),3,ink);
   // face
   circle(c,0,-67,23,Color(0xFFB97852));circle(c,-21,-68,5,Color(0xFFB97852));circle(c,21,-68,5,Color(0xFFB97852));
   // hair / hat
   if(chef){rr(c,Rect.fromLTWH(-22,-99,44,14),7,cream);circle(c,-11,-101,10,cream);circle(c,0,-106,12,cream);circle(c,12,-101,10,cream);}
   else {p..color=Color(0xFF49302A)..style=PaintingStyle.fill;c.drawArc(const Rect.fromLTWH(-22,-91,44,30),3.14,3.14,false,p);circle(c,-13,-88,7,Color(0xFF49302A));}
   circle(c,-8,-69,2.2,ink);circle(c,8,-69,2.2,ink);
   p..color=ink..style=PaintingStyle.stroke..strokeWidth=2;c.drawArc(Rect.fromLTWH(-7,-62,14,happy?9:4),0,3.14,false,p);p.style=PaintingStyle.fill;
   // role accessory
   if(role=='YOU'){circle(c,0,-37,5,Color(0xFFFFD166));}
   if(role=='API'){rr(c,Rect.fromLTWH(-12,-52,24,12),4,cream);txt(c,'API',-8,-51,7,ink,bold:true);}
   if(chef){rr(c,Rect.fromLTWH(-10,-43,20,13),4,Color(0xFF8C75C8));}
   c.restore();
 }
 @override void paint(Canvas canvas,Size size){
   final sx=size.width/360,sy=size.height/250;canvas.save();canvas.scale(sx,sy);
   rr(canvas,const Rect.fromLTWH(0,0,360,250),18,Color(0xFF211E31));
   // restaurant wall, window, kitchen pass
   rr(canvas,const Rect.fromLTWH(8,8,344,226),16,Color(0xFF342D48));
   rr(canvas,const Rect.fromLTWH(18,18,324,95),12,Color(0xFF443A59));
   for(int i=0;i<5;i++)circle(canvas,34+i*14,30,2,Color(0xFFFFD166).withOpacity(.8));
   rr(canvas,const Rect.fromLTWH(235,27,92,76),10,Color(0xFF272437));
   rr(canvas,const Rect.fromLTWH(244,36,74,58),7,Color(0xFF51476A));
   rr(canvas,const Rect.fromLTWH(252,49,58,9),4,Color(0xFF7C6A91));
   rr(canvas,const Rect.fromLTWH(250,74,62,20),5,Color(0xFF68577D));
   // floor
   rr(canvas,const Rect.fromLTWH(18,151,324,72),12,Color(0xFF51445A));
   line(canvas,const Offset(25,208),const Offset(335,208),Color(0xFF75627A),2);
   // table and kitchen counter
   rr(canvas,const Rect.fromLTWH(23,147,104,9),5,Color(0xFFB87954));rr(canvas,const Rect.fromLTWH(32,155,7,45),3,Color(0xFF80513F));rr(canvas,const Rect.fromLTWH(111,155,7,45),3,Color(0xFF80513F));
   rr(canvas,const Rect.fromLTWH(249,139,79,13),5,Color(0xFFB87954));rr(canvas,const Rect.fromLTWH(257,151,7,47),3,Color(0xFF80513F));rr(canvas,const Rect.fromLTWH(314,151,7,47),3,Color(0xFF80513F));
   // scene labels
   txt(canvas,'YOUR TABLE',24,125,9,teal,bold:true);txt(canvas,'KITCHEN',266,117,9,violet,bold:true);
   final phase=t*4;
   final requestX=mix(75,280,((t*1.6)%1));
   final returnX=mix(280,75,((t*1.6+.5)%1));
   person(canvas,72,198,teal,'YOU',happy:true);
   person(canvas,181,198,gold,'API',happy:true,wave:sin(t*pi*2)*4);
   person(canvas,291,198,violet,'CHEF',chef:true,happy:true);
   // request card moves from customer via waiter to chef
   final outbound=(t*1.6)%1;
   final ox=outbound<.5?mix(85,181,outbound*2):mix(181,285,(outbound-.5)*2);
   final oy=outbound<.5?145-sin(outbound*pi*2)*13:145-sin((outbound-.5)*pi*2)*13;
   rr(canvas,Rect.fromCenter(center:Offset(ox,oy),width:28,height:19),5,cream);
   txt(canvas,'ORDER',ox-12,oy-4,6,ink,bold:true);
   // return plate travels back, visible in second half
   final ret=(t*1.6+.5)%1;
   final rx=ret<.5?mix(285,181,ret*2):mix(181,85,(ret-.5)*2);
   if(ret>.18){circle(canvas,rx,132,12,Color(0xFFEFE7F8));circle(canvas,rx,132,7,Color(0xFFFFC66D));circle(canvas,rx-3,129,2,teal);circle(canvas,rx+3,135,2,Color(0xFFE98273));}
   // speech bubble changes with scene
   final msg=t<.25?'Can I get a snack?':t<.5?'I’ll take your order!':t<.75?'Chef, one snack!':'Order up! Yum!';
   rr(canvas,const Rect.fromLTWH(105,42,120,38),11,cream);
   p..color=cream..style=PaintingStyle.fill;final tail=Path()..moveTo(164,80)..lineTo(174,89)..lineTo(181,80)..close();canvas.drawPath(tail,p);
   txt(canvas,msg,115,54,10,ink,bold:true);
   // tiny sparkle
   final sparkle=sin(t*pi*8).abs();circle(canvas,220,30,2+sparkle*2,Color(0xFFFFD166));circle(canvas,140,104,1.5+sparkle,teal);
   // bottom story step
   final step=t<.25?'1  YOU ASK':t<.5?'2  WAITER CARRIES IT':t<.75?'3  CHEF PREPARES':'4  ANSWER RETURNS';
   rr(canvas,const Rect.fromLTWH(72,211,216,17),8,Color(0xFF252135));
   txt(canvas,step,116,214,8,Colors.white,bold:true);
   canvas.restore();
 }
 @override bool shouldRepaint(covariant _RestaurantStoryPainter old)=>old.t!=t;
}


class AnimatedLessonScene extends StatefulWidget {
 final String lessonId,title;
 const AnimatedLessonScene({super.key,required this.lessonId,required this.title});
 @override State<AnimatedLessonScene> createState()=>_AnimatedLessonSceneState();
}
class _AnimatedLessonSceneState extends State<AnimatedLessonScene> with SingleTickerProviderStateMixin {
 late final AnimationController _controller=AnimationController(vsync:this,duration:const Duration(seconds:9))..repeat();
 @override void dispose(){_controller.dispose();super.dispose();}
 @override Widget build(BuildContext context){
  if(widget.lessonId=='api') return const RestaurantStoryAnimation();
  final story=_lessonStories[widget.lessonId]??const _LessonStory('INPUT','WORK','RESULT','A tiny idea becomes a useful answer','A tiny idea becomes a useful answer.');
  return Card(clipBehavior:Clip.antiAlias,child:Padding(padding:const EdgeInsets.fromLTRB(12,14,12,12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Row(children:[const Icon(Icons.auto_awesome,color:Color(0xFFFFD166),size:17),const SizedBox(width:7),Expanded(child:Text('BYTE’S STORY • ${widget.title.toUpperCase()}',maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:10,letterSpacing:1,fontWeight:FontWeight.w900,color:Color(0xFFD0BCFF))))]),
   const SizedBox(height:4),Text(story.caption,style:const TextStyle(fontSize:13,color:Colors.white70)),
   const SizedBox(height:10),
   AnimatedBuilder(animation:_controller,builder:(context,_)=>CustomPaint(size:const Size(double.infinity,220),painter:_LessonStoryPainter(_controller.value,story))),
   const SizedBox(height:8),
   Text(story.takeaway,style:const TextStyle(height:1.4,fontWeight:FontWeight.w600)),
  ])));
 }
}
class _LessonStory {
 final String a,b,c,caption,takeaway;
 const _LessonStory(this.a,this.b,this.c,this.caption,this.takeaway);
}
const Map<String,_LessonStory> _lessonStories={
 'client':_LessonStory('YOUR PHONE','REQUEST','SERVER','Meet the two sides of a conversation','The client asks first. The server sends a response back.'),
 'request':_LessonStory('METHOD + URL','HEADERS','BODY','Byte builds a request, piece by piece','A request tells the server where to go, what to do, and what details to use.'),
 'methods':_LessonStory('GET • READ','POST • ADD','DELETE • REMOVE','Choose the right action for the job','The method tells the server what action you want.'),
 'status':_LessonStory('YOUR ASK','SERVER REPLY','STATUS CODE','Every answer comes with a little number','The status code gives the result: success, redirect, client issue, or server issue.'),
 'headers':_LessonStory('CONTENT TYPE','ACCEPT','AUTH TOKEN','Byte sticks labels on the package','Headers carry extra information about a request or response.'),
 'json':_LessonStory('OBJECT {}','VALUES','ARRAY []','Byte sorts data into neat little boxes','JSON uses objects and arrays to organise data in a format apps can exchange.'),
 'rest':_LessonStory('RESOURCE','URL','METHOD','A tidy shelf for things in your app','REST-style APIs name resources in URLs and use HTTP methods for actions.'),
 'pagination':_LessonStory('BIG LIST','PAGE 1','NEXT PAGE','A huge list gets split into little bites','Pagination sends manageable chunks instead of one giant response.'),
 'fetch':_LessonStory('SEND FETCH','CHECK OK?','READ JSON','Byte checks the parcel before opening it','Fetch needs you to check the HTTP status before trusting the response.'),
 'express':_LessonStory('REQUEST','MIDDLEWARE','ROUTE','A request walks through helpful stations','Express middleware can inspect or change a request before the route answers.'),
 'requests':_LessonStory('PYTHON','HTTP ASK','JSON ANSWER','Python sends a question and waits safely','Use timeouts, check the status, and then read the returned data.'),
 'fastapi':_LessonStory('TYPE HINT','VALIDATE','API ROUTE','Byte checks the shape before letting data in','FastAPI uses type hints and models to validate incoming data.'),
 'mongo':_LessonStory('DATABASE','COLLECTION','DOCUMENT','A cupboard full of organised cards','MongoDB stores documents inside collections.'),
 'indexes':_LessonStory('SEARCH','INDEX','FOUND FAST','Byte uses the book index instead of checking every page','Indexes speed up matching queries, but need storage and write work.'),
 'validation':_LessonStory('INPUT','RULE CHECK','SAFE DATA','Byte checks the ingredients before cooking','Validation checks types, required fields, ranges, and business rules.'),
 'testing':_LessonStory('GOOD CASE','BAD CASE','EDGE CASE','Byte tries more than the happy path','Test success, failure, permissions, and boundary values.'),
 'auth':_LessonStory('WHO ARE YOU?','CHECK ID','ALLOW?','First prove who you are, then check what you can do','Authentication identifies the caller; authorization checks permissions.'),
 'jwt':_LessonStory('CLAIMS','SIGNATURE','VERIFY','Byte checks the seal before trusting the note','A JWT signature protects integrity; the server must still validate its claims.'),
 'owasp':_LessonStory('USER A','CHANGE ID','ACCESS CHECK','Byte tests whether a locked door is really locked','The server must check access to each object, not trust an ID from the client.'),
 'cors':_LessonStory('WEB PAGE','BROWSER GATE','API','A browser checks which doors a page may use','CORS is a browser-enforced sharing rule, not an authentication system.'),
 'openapi':_LessonStory('ENDPOINT','SCHEMA','DOCS','Byte draws a map before the journey','OpenAPI describes endpoints, inputs, outputs, and data shapes.'),
 'performance':_LessonStory('MEASURE','FIND BOTTLENECK','IMPROVE','Byte finds the slow step before fixing it','Measure first, then improve the part that is actually slow.'),
 'webhooks':_LessonStory('EVENT','WEBHOOK','YOUR APP','A little doorbell rings when something happens','Webhook receivers should verify signatures and safely handle repeated events.'),
 'deploy':_LessonStory('BUILD','SHIP','HEALTH CHECK','Byte sends the app out into the world','A deployment needs configuration, secrets, health checks, monitoring, and rollback.'),
 'capstone':_LessonStory('PLAN','BUILD API','TEST & SHIP','Put all the pieces together','A real API project connects design, implementation, testing, and delivery.'),
 'dns-tls':_LessonStory('DOMAIN','DNS LOOKUP','TLS LOCK','Byte finds the right house and checks the lock','DNS finds the server; TLS protects the connection in transit.'),
 'cookies-sessions':_LessonStory('BROWSER','COOKIE','SESSION','A tiny ticket helps remember your visit','Cookies travel with browser requests; sessions keep state on the server.'),
 'graphql':_LessonStory('ASK FIELDS','GRAPHQL','JUST DATA','Byte asks for exactly the fields needed','GraphQL lets clients request a shaped selection of data.'),
 'grpc':_LessonStory('CLIENT','PROTO MESSAGE','SERVICE','Two services talk with a shared message plan','gRPC uses service definitions and structured messages for remote calls.'),
 'sql-relations':_LessonStory('CUSTOMER','ORDER','LINKED ROWS','Byte connects records without losing the relationships','Relational databases connect tables using keys and constraints.'),
 'transactions':_LessonStory('STEP ONE','STEP TWO','ALL OR NONE','Byte makes sure the whole deal succeeds together','A transaction groups changes so they commit together or roll back.'),
 'middleware-architecture':_LessonStory('INCOMING','MIDDLE LAYERS','HANDLER','A request passes through a team of helpers','Middleware separates shared concerns from the route’s main job.'),
 'files-upload':_LessonStory('CHOOSE FILE','UPLOAD','STORE SAFELY','Byte packs a file and sends it carefully','Validate file size and type, control access, and store uploads safely.'),
 'versioning-compatibility':_LessonStory('V1 CLIENT','API VERSION','V2 READY','Byte upgrades the road without stranding old cars','Version changes should preserve compatibility or provide a clear migration path.'),
 'retries-idempotency':_LessonStory('REQUEST','RETRY?','ONE RESULT','Byte avoids accidentally ordering dinner twice','Retries need limits and idempotency to prevent duplicate side effects.'),
 'observability':_LessonStory('LOGS','METRICS','TRACES','Byte follows clues to find what went wrong','Logs, metrics, and traces reveal different parts of system behaviour.'),
 'load-testing':_LessonStory('ONE USER','MANY USERS','WATCH LOAD','Byte checks how the system behaves in a crowd','Load tests reveal capacity limits, latency, and failure points.'),
 'queues-background-jobs':_LessonStory('NEW TASK','QUEUE','WORKER','Byte puts slow work in a waiting line','A queue lets background workers process tasks outside the request path.'),
 'api-qa-checklist':_LessonStory('CHECK INPUT','CHECK RULES','CHECK RESULT','Byte runs the final inspection','A QA checklist verifies behaviour, errors, security, and reliability before release.'),
};
class _LessonStoryPainter extends CustomPainter {
 final double t;final _LessonStory story;_LessonStoryPainter(this.t,this.story);
 static const ink=Color(0xFF29233A),cream=Color(0xFFFFE8C7),teal=Color(0xFF78DCCB),gold=Color(0xFFFFC66D),violet=Color(0xFFB9A3FF);
 final Paint p=Paint()..isAntiAlias=true;
 void rr(Canvas c,Rect r,double rad,Color color){p..color=color..style=PaintingStyle.fill;c.drawRRect(RRect.fromRectAndRadius(r,Radius.circular(rad)),p);}
 void circle(Canvas c,Offset o,double r,Color color){p..color=color..style=PaintingStyle.fill;c.drawCircle(o,r,p);}
 void line(Canvas c,Offset a,Offset b,Color color,double w){p..color=color..style=PaintingStyle.stroke..strokeWidth=w..strokeCap=StrokeCap.round;c.drawLine(a,b,p);p.style=PaintingStyle.fill;}
 void text(Canvas c,String s,Offset at,double size,Color color,{bool bold=false,double max=100}){final tp=TextPainter(text:TextSpan(text:s,style:TextStyle(fontSize:size,color:color,fontWeight:bold?FontWeight.w900:FontWeight.w600)),textDirection:TextDirection.ltr)..layout(maxWidth:max);tp.paint(c,at);}
 @override void paint(Canvas canvas,Size size){
  final sx=size.width/360,sy=size.height/220;canvas.save();canvas.scale(sx,sy);
  rr(canvas,const Rect.fromLTWH(0,0,360,220),16,Color(0xFF211E31));
  circle(canvas,const Offset(42,38),27,Color(0xFF443A59));circle(canvas,const Offset(322,34),34,Color(0xFF39314E));
  rr(canvas,const Rect.fromLTWH(12,139,336,64),13,Color(0xFF342D48));
  circle(canvas,const Offset(43,128),23,Color(0xFFB97852));rr(canvas,const Rect.fromLTWH(19,147,48,43),14,teal);
  circle(canvas,const Offset(35,126),2.5,ink);circle(canvas,const Offset(51,126),2.5,ink);
  p..color=ink..style=PaintingStyle.stroke..strokeWidth=2;canvas.drawArc(const Rect.fromLTWH(35,132,16,9),0,pi,false,p);p.style=PaintingStyle.fill;
  circle(canvas,const Offset(27,103),8,Color(0xFF49302A));circle(canvas,const Offset(39,98),11,Color(0xFF49302A));circle(canvas,const Offset(52,103),8,Color(0xFF49302A));
  text(canvas,'BYTE',const Offset(24,176),8,ink,bold:true);
  final labels=[story.a,story.b,story.c];final colors=[teal,gold,violet];final centers=[Offset(116,83),Offset(226,83),Offset(314,83)];
  for(int i=0;i<3;i++){
   final active=((t*3).floor()%3)==i;
   if(active)circle(canvas,centers[i],38,colors[i].withOpacity(.13));
   rr(canvas,Rect.fromCenter(center:centers[i],width:i==2?78:88,height:65),12,Color(0xFF51476A));
   rr(canvas,Rect.fromLTWH(centers[i].dx-(i==2?27:32),centers[i].dy-19,i==2?54:64,37),8,colors[i].withOpacity(.2));
   if(i==0){rr(canvas,Rect.fromCenter(center:centers[i],width:27,height:22),5,cream);line(canvas,Offset(centers[i].dx-7,centers[i].dy-5),Offset(centers[i].dx+7,centers[i].dy-5),ink,2);line(canvas,Offset(centers[i].dx-7,centers[i].dy+2),Offset(centers[i].dx+5,centers[i].dy+2),ink,2);}
   if(i==1){circle(canvas,centers[i],13,cream);circle(canvas,centers[i],7,gold);circle(canvas,Offset(centers[i].dx+18,centers[i].dy-14),5,teal);}
   if(i==2){rr(canvas,Rect.fromCenter(center:centers[i],width:28,height:24),6,cream);circle(canvas,Offset(centers[i].dx-6,centers[i].dy-2),2,ink);circle(canvas,Offset(centers[i].dx+6,centers[i].dy-2),2,ink);line(canvas,Offset(centers[i].dx-6,centers[i].dy+6),Offset(centers[i].dx+6,centers[i].dy+6),ink,2);}
   text(canvas,labels[i],Offset(centers[i].dx-(i==2?35:42),122),8,Colors.white,bold:true,max:84);
   if(i<2){line(canvas,Offset(centers[i].dx+45,83),Offset(centers[i+1].dx-45,83),Color(0xFF8B7AA8),3);circle(canvas,Offset(centers[i].dx+55,83),3,cream);}
  }
  final phase=(t*3)%3;final segment=phase.floor();final local=phase-segment;
  final x=segment==0?116+(226-116)*local:226+(314-226)*local;
  final y=83-sin(local*pi)*19;
  circle(canvas,Offset(x,y),13,Colors.white.withOpacity(.12));circle(canvas,Offset(x,y),7,cream);circle(canvas,Offset(x-2,y-2),2,teal);
  rr(canvas,const Rect.fromLTWH(86,157,252,22),10,Color(0xFF252135));
  final stage=segment==0?'1  ${story.a}':segment==1?'2  ${story.b}':'3  ${story.c}';
  text(canvas,stage,const Offset(101,163),9,Colors.white,bold:true,max:230);
  rr(canvas,Rect.fromLTWH(88,188,248*(t%1),4),2,teal);
  canvas.restore();
 }
 @override bool shouldRepaint(covariant _LessonStoryPainter old)=>old.t!=t||old.story!=story;
}

class ByteVisual extends StatelessWidget {
 final String lessonId; const ByteVisual({super.key,required this.lessonId});
 @override Widget build(BuildContext context){
  final (a,b,c,icons)=switch(lessonId){
   'api'=>('YOUR APP','API WAITER','SERVER KITCHEN',[Icons.phone_android,Icons.swap_horiz,Icons.dns]),
   'client'=>('CLIENT','ASKS','SERVER',[Icons.phone_android,Icons.arrow_forward,Icons.dns]),
   'methods'=>('GET  •  READ','POST  •  ADD','DELETE  •  REMOVE',[Icons.visibility,Icons.add_circle_outline,Icons.delete_outline]),
   'json'=>('OBJECT','LABELLED DATA','ARRAY',[Icons.data_object,Icons.arrow_forward,Icons.list]),
   'auth'=>('WHO ARE YOU?','IDENTITY CHECK','WHAT CAN YOU DO?',[Icons.person,Icons.verified_user,Icons.lock]),
   'testing'=>('GOOD INPUT','TRY THE API','CHECK THE ANSWER',[Icons.check_circle_outline,Icons.science,Icons.fact_check]),
   _=>('INPUT','PROCESS','ANSWER',[Icons.input,Icons.settings,Icons.output])
  };
  return Card(child:Padding(padding:const EdgeInsets.symmetric(vertical:16,horizontal:10),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('SEE HOW IT WORKS',style:TextStyle(fontSize:11,color:Color(0xFFD0BCFF),fontWeight:FontWeight.bold)),const SizedBox(height:14),Row(children:List.generate(3,(i)=>Expanded(child:Row(children:[Expanded(child:Column(children:[Icon(icons[i],size:28,color:const Color(0xFFBCA7FF)),const SizedBox(height:7),Text([a,b,c][i],textAlign:TextAlign.center,style:const TextStyle(fontSize:10,fontWeight:FontWeight.bold))])),if(i<2)const Icon(Icons.arrow_forward,color:Color(0xFF6BD6C4),size:18)]))))])));
 }
}

class LabPage extends StatefulWidget{const LabPage({super.key});@override State<LabPage> createState()=>_LabPageState();}
class _LabPageState extends State<LabPage>{
 final url=TextEditingController(text:'https://jsonplaceholder.typicode.com/posts/1'),headers=TextEditingController(text:'{\n \"Accept\":\"application/json\"\n}'),body=TextEditingController(text:'{\n \"title\":\"Hello API\",\n \"body\":\"Testing a request\",\n \"userId\":1\n}');
 String method='GET',result='';int? status;bool loading=false;String? error;int? millis;Map<String,String> responseHeaders={};
 @override void dispose(){url.dispose();headers.dispose();body.dispose();super.dispose();}
 Future<void> send()async{FocusScope.of(context).unfocus();Uri uri;Map<String,dynamic> h;dynamic b;try{uri=Uri.parse(url.text.trim());if(!uri.hasScheme||!['http','https'].contains(uri.scheme)||uri.host.isEmpty)throw const FormatException('Enter a valid HTTP or HTTPS URL.');final parsed=jsonDecode(headers.text);if(parsed is! Map<String,dynamic>)throw const FormatException('Headers must be a JSON object.');h=parsed;b=body.text.trim().isEmpty?null:jsonDecode(body.text);}catch(e){setState(()=>error=e.toString());return;}setState(() { loading=true; error=null; status=null; result=''; });final sw=Stopwatch()..start();final client=http.Client();try{final req=http.Request(method,uri);h.forEach((k,v)=>req.headers[k]=v.toString());if(['POST','PUT','PATCH'].contains(method)&&b!=null){req.headers.putIfAbsent('Content-Type',()=>'application/json');req.body=jsonEncode(b);}final streamed=await client.send(req).timeout(const Duration(seconds:25));final res=await http.Response.fromStream(streamed).timeout(const Duration(seconds:25));sw.stop();setState(() { status=res.statusCode; result=res.body; responseHeaders=res.headers; millis=sw.elapsedMilliseconds; loading=false; });}catch(e){sw.stop();setState(() { error=e.toString(); millis=sw.elapsedMilliseconds; loading=false; });}finally{client.close();}}
 String pretty(String s){try{return const JsonEncoder.withIndent('  ').convert(jsonDecode(s));}catch(_){return s.isEmpty?'(empty body)':s;}}
 @override Widget build(BuildContext c)=>ListView(padding:const EdgeInsets.all(18),children:[const Text('API Lab',style:TextStyle(fontSize:26,fontWeight:FontWeight.w800)),const SizedBox(height:6),const Text('Send a real HTTP request and inspect its response. Start with the safe demo endpoint.',style:TextStyle(color:Colors.white60)),const SizedBox(height:14),Card(child:Padding(padding:const EdgeInsets.all(15),child:Column(children:[Row(children:[SizedBox(width:105,child:DropdownButtonFormField<String>(value:method,decoration:const InputDecoration(labelText:'Method',border:OutlineInputBorder()),items:['GET','POST','PUT','PATCH','DELETE','HEAD'].map((m)=>DropdownMenuItem(value:m,child:Text(m))).toList(),onChanged:loading?null:(v)=>setState(()=>method=v??'GET'))),const SizedBox(width:8),Expanded(child:TextField(controller:url,decoration:const InputDecoration(labelText:'Request URL',border:OutlineInputBorder()),keyboardType:TextInputType.url))]),const SizedBox(height:10),TextField(controller:headers,minLines:2,maxLines:4,style:const TextStyle(fontFamily:'monospace',fontSize:12),decoration:const InputDecoration(labelText:'Headers (JSON)',border:OutlineInputBorder())),const SizedBox(height:10),TextField(controller:body,minLines:3,maxLines:6,style:const TextStyle(fontFamily:'monospace',fontSize:12),decoration:const InputDecoration(labelText:'JSON body (POST / PUT / PATCH)',border:OutlineInputBorder())),const SizedBox(height:12),SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:loading?null:send,icon:loading?const SizedBox(width:16,height:16,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.send),label:Text(loading?'Sending…':'Send request')))]))),const Card(child:Padding(padding:EdgeInsets.all(13),child:Text('Safety: only call services you own or are authorized to test. Do not paste passwords, private tokens, or personal data. Requests go directly from this device; there is no private proxy.',style:TextStyle(color:Colors.white60,fontSize:12)))),if(error!=null)Card(child:Padding(padding:const EdgeInsets.all(14),child:Text('Request error\n'+error!,style:const TextStyle(color:Colors.orangeAccent)))),if(status!=null)Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('RESPONSE • '+status.toString()+' • '+(millis??0).toString()+' ms',style:const TextStyle(fontWeight:FontWeight.bold)),const Divider(),const Text('BODY'),SelectableText(pretty(result),style:const TextStyle(fontFamily:'monospace',fontSize:12)),const Divider(),const Text('HEADERS'),...responseHeaders.entries.map((e)=>Text(e.key+': '+e.value,style:const TextStyle(fontSize:11,fontFamily:'monospace')))]))),const SizedBox(height:14),const Text('Suggested practice',style:TextStyle(fontWeight:FontWeight.bold)),OutlinedButton(onPressed:loading?null:()=>setState(() { method='GET'; url.text='https://jsonplaceholder.typicode.com/posts'; }),child:const Text('GET a collection')),OutlinedButton(onPressed:loading?null:()=>setState(() { method='POST'; url.text='https://jsonplaceholder.typicode.com/posts'; body.text='{"title":"API Academy","body":"My first POST","userId":1}'; }),child:const Text('POST a sample resource'))]);
}

