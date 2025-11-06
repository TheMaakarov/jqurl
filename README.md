# jqurl 🚀

A command-line utility that safely combines `curl` and `jq` for working with JSON APIs. It provides a convenient wrapper around the common pattern of `curl ... | jq ...` with added safety features and sensible defaults.

## Features ✨

- Automatically adds `Accept: application/json` header unless overridden
- Fails on HTTP errors using `--fail-with-body` (on supported curl versions) or `--fail`
- Safe execution with `set -euo pipefail`
- Flexible argument handling for both curl and jq options
- Sensible defaults for jq filtering (uses `.` if no filter specified)

## Installation 📦

Ensure you have both `curl` and `jq` installed on your system. Then:

1. Download the `jqurl` script
2. Make it executable: `chmod +x jqurl`
3. Move it to your PATH: `sudo mv jqurl /usr/local/bin/`

## Usage 🔧

```bash
jqurl [CURL_ARGS ...] URL
jqurl [CURL_ARGS ...] URL -- [JQ_ARGS ...]
jqurl [CURL_ARGS ...] -f|--filter 'JQ_PROGRAM' URL
```

### Examples

1. Simple GET request with default JSON formatting:
```bash
jqurl https://api.github.com/repos/stedolan/jq
```

2. Authenticated request with custom jq filter:
```bash
jqurl -H 'Authorization: Bearer TOKEN' https://api.example.com/items -- '.data[] | {id, name}'
```

3. POST request with data and specific field filtering:
```bash
jqurl -X POST -d '{"q":"hi"}' -f '.results' https://api.example.com/search
```

## Notes

- Everything before a literal `--` is passed to curl
- Everything after `--` is passed to jq unchanged
- If no jq program is given, defaults to `.` (identity filter)
- Automatically adds `Accept: application/json` header unless overridden with `-H`
- Uses `--fail-with-body` for better error reporting on supported curl versions

## License

MIT

## Version

Current version: 0.1.1
