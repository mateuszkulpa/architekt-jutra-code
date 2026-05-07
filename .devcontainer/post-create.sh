#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

copy_if_missing() {
  local source_file="$1"
  local target_file="$2"
  if [ -f "$source_file" ] && [ ! -f "$target_file" ]; then
    cp "$source_file" "$target_file"
    echo "Created $target_file from $source_file"
  fi
}

copy_if_missing litellm/.env.example litellm/.env
copy_if_missing plugins/ai-description/.env.example plugins/ai-description/.env.local

chmod +x ./mvnw ./mcp-server/mvnw ./start-dev.sh

install_node_dependencies() {
  local dir="$1"
  if [ -f "$dir/package-lock.json" ]; then
    echo "Installing Node dependencies in $dir"
    (cd "$dir" && npm ci)
  elif [ -f "$dir/package.json" ]; then
    echo "Installing Node dependencies in $dir"
    (cd "$dir" && npm install)
  fi
}

install_node_dependencies src/main/frontend
for dir in plugins/*/; do
  if [ -f "$dir/package.json" ]; then
    install_node_dependencies "${dir%/}"
  fi
done

echo "Preparing Maven dependencies for the host app"
./mvnw -q -DskipTests -Dskip.jooq.generation=true dependency:go-offline

echo "Preparing Maven dependencies for the MCP server"
(cd mcp-server && ./mvnw -q -DskipTests dependency:go-offline)

echo "Dev container setup complete. Run ./start-dev.sh to start Docker Compose, Spring Boot, MCP, and plugins."
