# open-code-review-container

This repository contains a `Dockerfile` that can be used to build a container image
that includes [Open Code Review](https://github.com/alibaba/open-code-review) (OCR),
an AI-powered code review tool created by a team at Alibaba.

Open Code Review reads Git diffs, sends them to a Large Language Model (LLM),
generates review feedback, and has a web GUI for exploring past review sessions.

Pre-built images are hosted on GitHub Container Registry (GHCR):

- `ghcr.io/eecavanna/open-code-review:main` — latest build from `main` branch
- `ghcr.io/eecavanna/open-code-review:<version>` — release builds (e.g. `:1.0.0`)

## Usage

Here's how you can start a container based on either of those images.

### Prerequisites

- **Docker** is installed
- You have an **API key** for an LLM access provider (e.g. OpenAI)

### Create config directory

Open Code Review stores its [configuration](https://open-codereview.ai/docs/configuration) file at
`~/.opencodereview/config.json` (within the container). In order to preserve the configuration file
across container instances, we'll mount a local directory at that path.

```sh
mkdir -p ~/.opencodereview
```

> You can create the directory anywhere on your local computer, as long as you adjust
> the local path part of `docker run`'s `-v` option below accordingly.

### Configure Open Code Review (one time setup)

```sh
docker run --rm -it \
  -v ~/.opencodereview:/root/.opencodereview \
  ghcr.io/eecavanna/open-code-review:main config provider
```

That will launch an interactive configuration TUI (terminal user interface),
which you can use to configure Open Code Review.

> [!TIP]
> At the "Select a provider" prompt, press the left/right arrows to switch between
> "Official", "Custom", and "Manual" panels.

At this point (if you're curious), you can view the resulting configuration file at:

```sh
cat ~/.opencodereview/config.json
```

### Test communication with the LLM

Sometimes, you might be wondering whether the container can still access the LLM access provider
you configured. In those situations, you can run this `... llm test` command to test it out.

```sh
$ docker run --rm -it \
  -v ~/.opencodereview:/root/.opencodereview \
  ghcr.io/eecavanna/open-code-review:main llm test
```

<details>
<summary>Show/hide example output</summary>

```yaml
Source: OCR config file
URL:    ...
Model:  ...
I am open-code-review, a code review assistant developed by Alibaba that runs in your command-line environment.
✓ Connection test successful
✓ Tool-call round trip verified
```

</details>

### Start a code review

It's time to do a code review.

Here, we mount the current directory at `/code` within the container,
and run `ocr review` (with or without additional arguments) there.

The container's entrypoint is `ocr`, so any additional options appended
to these commands will be passed to `ocr`.

```sh
# Review all uncommitted changes.
docker run --rm -it \
  -v ~/.opencodereview:/root/.opencodereview \
  -v "$PWD":/code -w /code \
  ghcr.io/eecavanna/open-code-review:main review
```

```sh
# Review the current branch with respect to the `main` branch.
docker run --rm -it \
  -v ~/.opencodereview:/root/.opencodereview \
  -v "$PWD":/code -w /code \
  ghcr.io/eecavanna/open-code-review:main review --from main
```

```sh
# Review the latest commit on the current branch.
docker run --rm -it \
  -v ~/.opencodereview:/root/.opencodereview \
  -v "$PWD":/code -w /code \
  ghcr.io/eecavanna/open-code-review:main review --commit HEAD
```

```sh
# Review an arbitrary commit.
docker run --rm -it \
  -v ~/.opencodereview:/root/.opencodereview \
  -v "$PWD":/code -w /code \
  ghcr.io/eecavanna/open-code-review:main review --commit abc123
```

The full list of CLI options is available in the
[CLI Reference](https://open-codereview.ai/docs/cli-reference)
section of the Open Code Review documentation.

> [!TIP]
> If your LLM access provider is **rate limiting** Open Code Review,
> it might be because Open Code Review is reviewing too many things
> in parallel. You can append `--concurrency 4` to have it review
> only up to four things at once (the default is `8`).
>
> ```sh
> docker run --rm -it \
>  -v ~/.opencodereview:/root/.opencodereview \
>  -v "$PWD":/code -w /code \
>  ghcr.io/eecavanna/open-code-review:main review --commit abc123 \
>  --concurrency 4
>

### Shell alias

Once you understand the structure of the `docker run` command,
you can save yourself some typing and cognitive load by abstracting
the command in a shell function (or, alternatively, a shell alias).

Here's how you can make a shell function called `ocr` that runs the
`docker run` command. It appends any additional arguments you pass in.
You can stick this in your `~/.zshrc` file (or similar).

```sh
ocr() {
  docker run --rm -it \
    -v ~/.opencodereview:/root/.opencodereview \
    -v "$PWD":/code -w /code \
    ghcr.io/eecavanna/open-code-review:main "$@"
}
```

Then use it as if the Open Code Review CLI were [installed locally](https://open-codereview.ai/docs/installation):

```sh
ocr review --from main
ocr review --preview
ocr --help
```

### Inspect review sessions

Reviews are saved as sessions under the mounted configuration directory. You can view them with:

```sh
docker run --rm -it \
  -v ~/.opencodereview:/root/.opencodereview \
  ghcr.io/eecavanna/open-code-review:main session list
```

### View sessions in the Web GUI

Open Code Review has a [built-in web GUI](https://open-codereview.ai/docs/viewer) that you can use
to view the review sessions stored in `~/.opencodereview/sessions/` on your host machine.

You can launch it by running this command (typically done in a separate terminal window, since it
will take over the terminal until you stop the container):

```sh
docker run --rm \
  -v ~/.opencodereview:/root/.opencodereview \
  -p 5483:5483 \
  ghcr.io/eecavanna/open-code-review:main viewer --addr :5483 --open=never
```

> The `--open=never` tells it not to try to launch a web browser within the container.

Then, visit <http://localhost:5483> in your web browser to access it. I recommend
clicking on a session ID and looking at the token usage metrics and review comments.

When you're done using it, you can press `^C` to stop the container.

## Build image locally

Here's how you can build the container image locally, based on the contents of the repository.

```sh
docker build -t open-code-review:local .
docker run --rm open-code-review:local --version
```
