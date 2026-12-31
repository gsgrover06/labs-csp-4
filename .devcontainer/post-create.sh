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
