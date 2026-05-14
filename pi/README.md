# Pi defaults

This directory contains default Pi resources baked into the Docker image at build time.

Current layout:

- `agent/settings.json` - default global Pi settings copied into the image

At runtime, these defaults are only used to initialize a user's mounted Pi config directory if the corresponding files do not already exist.
