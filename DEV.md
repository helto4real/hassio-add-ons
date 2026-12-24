# Building the add-on

The image is built from a released version of [go-daemon](https://github.com/helto4real/go-daemon), set by `GO_DAEMON_VERSION` in `presence/Dockerfile`. You need Docker with buildx, and `jq`.

Build for every architecture in `presence/config.json`, without publishing anything:

`./presence/build.sh`

Build a local copy of go-daemon, to test a change before it is released:

`GO_DAEMON_PATH=/path/to/go-daemon ./presence/build.sh`

Publish to Docker Hub:

`docker login`

`./presence/build.sh --push`
