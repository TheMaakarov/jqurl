# jqurl 🚀

A command-line utility that safely combines `curl` and `jq` for working with JSON APIs. It provides a convenient wrapper around the common pattern of `curl ... | jq ...` with added safety features and sensible defaults.

## Features ✨

- Automatically adds `Accept: application/json` header unless overridden
- Fails on HTTP errors using `--fail-with-body` (on supported curl versions) or `--fail`
- Safe execution with `set -euo pipefail`
- Flexible argument handling for both curl and jq options
- Sensible defaults for jq filtering (uses `.` if no filter specified)

## Installation 📦

Ensure you have both `curl` and `jq` installed on your system. Then choose one of the following installation methods:

### Option A: Debian/Ubuntu (using .deb package)

```bash
# Download the .deb package
wget https://github.com/TheMaakarov/jqurl/releases/download/v0.1.1/jqurl_0.1.1_all.deb

# Install using dpkg
sudo dpkg -i jqurl_0.1.1_all.deb || sudo apt -f install

# Alternative: using apt (moves the .deb to /tmp first)
sudo apt install /tmp/jqurl_0.1.1_all.deb
```

### Option B: Arch Linux (using PKGBUILD)

```bash
# Download and extract the PKGBUILD package
wget https://github.com/TheMaakarov/jqurl/releases/download/v0.1.1/jqurl-PKGBUILD-0.1.1.tar.gz
tar -xzf jqurl-PKGBUILD-0.1.1.tar.gz
cd build/arch

# Build and install
makepkg -si
```

### Option C: Manual Installation (any Linux distribution)

```bash
# Download the script
curl -fsSL https://raw.githubusercontent.com/TheMaakarov/jqurl/v0.1.1/jqurl -o jqurl

# Make executable and install
chmod +x jqurl
sudo install -Dm755 jqurl /usr/local/bin/jqurl
```

### Building from Source

If you want to build the packages yourself:

```bash
# Clone the repository
git clone https://github.com/TheMaakarov/jqurl.git
cd jqurl

# Build all available packages
make

# This will generate:
# - jqurl-0.1.1.tar.gz
# - build/jqurl_0.1.1_all.deb
# - build/rpm/RPMS/noarch/jqurl-0.1.1-1.noarch.rpm (if rpmbuild is available)
# - build/jqurl-PKGBUILD-0.1.1.tar.gz
```

## Uninstallation

To remove jqurl from your system, use the appropriate method based on how you installed it:

### Debian/Ubuntu
```bash
sudo apt remove jqurl
# or
sudo dpkg -r jqurl
```

### Arch Linux
```bash
sudo pacman -R jqurl
```

### Manual Installation
```bash
sudo rm /usr/local/bin/jqurl
```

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
