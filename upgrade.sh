#!/usr/bin/env bash
# Adds a virtual desktop (AWT, Swing, applets), Tomcat 9 (servlets) and gcc (JNI).
# Run from the repository root after setup.sh. Lab files are not touched.
set -e
[ -f .devcontainer/devcontainer.json ] || { echo "Run setup.sh first"; exit 1; }

cat > .devcontainer/devcontainer.json <<'EOF'
{
  "name": "4th Sem Labs",
  "dockerComposeFile": "docker-compose.yml",
  "service": "app",
  "workspaceFolder": "/workspaces/${localWorkspaceFolderBasename}",
  "features": {
    "ghcr.io/devcontainers/features/desktop-lite:1": {}
  },
  "forwardPorts": [5432, 6080, 8080],
  "portsAttributes": {
    "6080": { "label": "Desktop" },
    "8080": { "label": "Tomcat" }
  },
  "postCreateCommand": "bash .devcontainer/post-create.sh",
  "remoteEnv": {
    "CATALINA_HOME": "/home/vscode/tomcat",
    "CLASSPATH": ".:${containerWorkspaceFolder}/lib/postgresql.jar:/home/vscode/tomcat/lib/servlet-api.jar"
  },
  "customizations": {
    "vscode": {
      "extensions": [
        "vscjava.vscode-java-pack",
        "mtxr.sqltools",
        "mtxr.sqltools-driver-pg"
      ],
      "settings": {
        "sqltools.connections": [
          {
            "name": "labdb",
            "driver": "PostgreSQL",
            "server": "localhost",
            "port": 5432,
            "database": "labdb",
            "username": "student",
            "password": "student"
          }
        ]
      }
    }
  }
}
EOF

cat > .devcontainer/post-create.sh <<'EOF'
#!/usr/bin/env bash
set -e
# An outdated Yarn repo in some base images can break apt-get update
sudo rm -f /etc/apt/sources.list.d/yarn.list
sudo apt-get update
sudo apt-get install -y postgresql-common build-essential libxext6 libxrender1 libxtst6 libxi6
# Client tools must match the PostgreSQL 17 server
sudo /usr/share/postgresql-common/pgdg/apt.postgresql.org.sh -y
sudo apt-get install -y postgresql-client-17
mkdir -p lib "$HOME/tomcat"
curl -fsSL -o lib/postgresql.jar \
  https://repo1.maven.org/maven2/org/postgresql/postgresql/42.7.7/postgresql-42.7.7.jar
curl -fsSL https://repo1.maven.org/maven2/org/apache/tomcat/tomcat/9.0.98/tomcat-9.0.98.tar.gz \
  | tar -xz -C "$HOME/tomcat" --strip-components=1
chmod +x "$HOME"/tomcat/bin/*.sh
EOF

echo "Done. Now run: Codespaces: Rebuild Container"