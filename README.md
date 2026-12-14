# OGX Demo Distribution

A demo distribution descriptor to be used with [LlamaChat](http://github.com/mcaimi/llamachat)
Can be made to work with the community OGX Operator on Openshift/K8s with minimal effort. Still not tested though.

## Requirements

- Python 3.13 or 3.14
- [uv](https://docs.astral.sh/uv/)
- OGX 2.0.0

## Build Stack

1. Create the virtual environment and install the pinned dependencies

```bash
$ uv venv -p 3.14 .venv
$ uv sync
```

2. Install the provider dependencies required by the run config

```bash
$ uv run ogx stack list-deps run-config/ogx-dev-run.yaml | xargs -L1 uv pip install
```

3. Run Stack

```bash
$ uv run ogx run run-config/ogx-dev-run.yaml --insecure
```

Alternatively, use the startup script, which sets the environment variables below (with defaults) for the stack process only and forwards any extra arguments to `ogx run`:

```bash
$ ./start-stack.sh
$ INFERENCE_URL=http://192.168.64.1:11434 BING_API_KEY=... ./start-stack.sh
```

The server listens on port `8321` by default. OGX enforces TLS unless `--insecure` is passed: for anything other than local development, set `tls_certfile` and `tls_keyfile` in the `server:` section of the run config and drop the flag.

## Environment variables

| Variable | Default | Description |
|----------|---------|-------------|
| `INFERENCE_URL` | `http://localhost:11434` | Ollama endpoint |
| `VLLM_ENDPOINT` | - | vLLM OpenAI-compatible endpoint |
| `VLLM_APITOKEN` | - | vLLM API token |
| `BING_API_KEY` | empty | API key for the Bing web search provider |
| `LOCAL_STORAGE_DIR` | `~/.ogx/distributions/ogx-dev-stack` | Base directory for uploaded files |
| `SQLITE_STORAGE_DIR` | `~/.ogx/distributions/ogx-dev-stack/storage` | Directory for the SQLite KV and SQL stores |

`start-stack.sh` also reads:

| Variable | Default | Description |
|----------|---------|-------------|
| `OGX_RUN_CONFIG` | `run-config/ogx-dev-run.yaml` | Run config to start |
| `OGX_INSECURE` | `true` | Pass `--insecure` to disable TLS enforcement |

It defaults `VLLM_ENDPOINT` to `http://localhost:8080/v1` and `VLLM_APITOKEN` to `fake`.

## MCP servers and web search

Since OGX 2.0 there is no `tool_runtime` API and no `tool_groups`:

- MCP servers are declared in the top-level `connectors:` section and referenced from Responses API requests by `connector_id`.
- File search is built into the Responses API and uses the configured `vector_io` providers.
- Web search is served by the `web_search` API and its providers.

## A word on default config

- The run config provided is an example of how to build an OGX installation
- It is really suggested to add your own providers (e.g. llama-cpp, ollama, vLLM, OpenAI...) and your own vector DB (faiss is not really production ready)
