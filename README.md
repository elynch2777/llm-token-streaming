# llm-token-streaming

A minimal Flask application demonstrating how to serve Large Language Models (LLMs) as **token-streaming microservices**, including a simple chatbot UI for interactive demos.

The goal of this project is to **demystify LLM serving** by showing how token streaming works end-to-end—without relying on heavy frameworks or abstracted “magic.”

---

## Running with Docker

This project includes a simple production-style setup using Docker Compose,
with nginx acting as a reverse proxy in front of the Flask application.

```bash
docker compose up --build
```

## Why this exists

Most LLM demos return a full response only after generation is complete. In real-world systems, this leads to:

* Slower perceived latency
* Poor UX for long generations
* Inefficient use of compute under load

Token streaming solves this by **sending tokens incrementally as they’re generated**, enabling:

* Faster time-to-first-token
* A more responsive, chat-like experience
* Better throughput via request queuing and backpressure

This repository demonstrates how to build that behavior from first principles.

---

## What is token streaming?

Token streaming is a response delivery pattern where the server sends **partial output continuously** instead of waiting for a full response.

You’ve seen this pattern before:

* Video & audio streaming
* File downloads
* Live logs and server-sent events

Here, we apply the same idea to **language model generation**, streaming one (or a few) tokens at a time over HTTP.

---

## Model choice

This demo uses **`distilgpt2`** because:

* It runs locally on most machines (CPU-friendly)
* Startup time is fast
* It clearly illustrates token-by-token generation
* It avoids GPU / infrastructure complexity

The focus is on **serving architecture**, not model quality.

---

## What this project demonstrates

* Token-level streaming over HTTP
* Serving LLMs as microservices
* A lightweight chatbot interface for testing
* Generative AI deployments **without framework abstraction**
* How modern chat UX actually works under the hood

---

## How to run

```bash
python3 app.py
```

Then open your browser and visit:

```
http://localhost:5000
```

You’ll see a simple chat UI where responses stream in token by token.

---

## What this is *not*

* ❌ A production-ready LLM server
* ❌ A benchmark or model comparison
* ❌ A framework-driven solution

This is intentionally **simple, explicit, and educational**.

---

## Who this is for

* Engineers learning how ChatGPT-style streaming works
* People building custom LLM backends
* Anyone curious about generative AI infrastructure
* Folks who want fewer abstractions and more understanding

---

## Future ideas

* Swap in other Hugging Face models
* Add Server-Sent Events (SSE) vs chunked responses
* WebSocket-based streaming
* Request queueing and concurrency limits
* Streaming metadata (tokens/sec, latency)

---

## License

MIT
