# dev_tools

Creates white-label apps from a template project.

## Installation

An app-private package of this template, used as a dev dependency:

```yaml
dev_dependencies:
  dev_tools:
    path: packages/dev_tools
```

Run it with `dart run dev_tools:dev_tools`, or through `make whitelabel-setup`.

## Usage

`dev_tools whitelabel create <destination>` copies the current Flutter
template (or `--template <dir>`) to `<destination>`, excluding `.git` and
project-defined paths. The destination must be new, or empty with `--force`.

> Note: Please see the files at `lib/src/commands` for full understanding.