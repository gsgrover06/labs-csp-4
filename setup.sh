#!/usr/bin/env bash
# Creates the Codespace config and starter files for the Java and DBMS labs.
# Run once from the root of your repository. Existing files with these names are overwritten.
set -e
mkdir -p .devcontainer java dbms lib

cat > .devcontainer/devcontainer.json <<'EOF'
{
  "name": "4th Sem Labs",
  "dockerComposeFile": "docker-compose.yml",
  "service": "app",
  "workspaceFolder": "/workspaces/${localWorkspaceFolderBasename}",
  "forwardPorts": [5432],
  "postCreateCommand": "bash .devcontainer/post-create.sh",
  "remoteEnv": {
    "CLASSPATH": ".:${containerWorkspaceFolder}/lib/postgresql.jar"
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

cat > .devcontainer/docker-compose.yml <<'EOF'
services:
  app:
    image: mcr.microsoft.com/devcontainers/java:21-bookworm
    volumes:
      - ../..:/workspaces:cached
    command: sleep infinity
    network_mode: service:db
    environment:
      PGHOST: localhost
      PGUSER: student
      PGPASSWORD: student
      PGDATABASE: labdb
    depends_on:
      db:
        condition: service_healthy

  db:
    image: postgres:17
    restart: unless-stopped
    environment:
      POSTGRES_USER: student
      POSTGRES_PASSWORD: student
      POSTGRES_DB: labdb
    volumes:
      - pgdata:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U student -d labdb"]
      interval: 5s
      timeout: 5s
      retries: 10

volumes:
  pgdata:
EOF

cat > .devcontainer/post-create.sh <<'EOF'
#!/usr/bin/env bash
set -e
# An outdated Yarn repo in some base images can break apt-get update
sudo rm -f /etc/apt/sources.list.d/yarn.list
sudo apt-get update
sudo apt-get install -y postgresql-client
mkdir -p lib
curl -fsSL -o lib/postgresql.jar \
  https://repo1.maven.org/maven2/org/postgresql/postgresql/42.7.7/postgresql-42.7.7.jar
EOF

cat > java/Hello.java <<'EOF'
public class Hello {
    public static void main(String[] args) {
        System.out.println("Java is working");
    }
}
EOF

cat > java/JdbcTest.java <<'EOF'
import java.sql.*;

public class JdbcTest {
    public static void main(String[] args) throws SQLException {
        String url = "jdbc:postgresql://localhost:5432/labdb";
        try (Connection con = DriverManager.getConnection(url, "student", "student");
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery("SELECT version()")) {
            rs.next();
            System.out.println(rs.getString(1));
        }
    }
}
EOF

cat > dbms/lab01.sql <<'EOF'
DROP TABLE IF EXISTS student;

CREATE TABLE student (
    usn  VARCHAR(10) PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    sem  INT CHECK (sem BETWEEN 1 AND 8)
);

INSERT INTO student VALUES ('S001', 'Asha', 4), ('S002', 'Ravi', 4);

SELECT * FROM student;
EOF

cat > .gitignore <<'EOF'
*.class
lib/
EOF

echo "Done. Commit the files, then run: Codespaces: Rebuild Container"