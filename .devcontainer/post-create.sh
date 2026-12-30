#!/usr/bin/env bash
set -e
# An outdated Yarn repo in some base images can break apt-get update
sudo rm -f /etc/apt/sources.list.d/yarn.list
sudo apt-get update
sudo apt-get install -y postgresql-client
mkdir -p lib
curl -fsSL -o lib/postgresql.jar \
  https://repo1.maven.org/maven2/org/postgresql/postgresql/42.7.7/postgresql-42.7.7.jar
