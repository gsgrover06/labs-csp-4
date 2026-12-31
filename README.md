# 4th Sem Labs: Java and DBMS

Assumes `setup.sh` and `upgrade.sh` have been run and the container rebuilt.

## At a glance

| Item | Value |
|---|---|
| Java | 21 |
| PostgreSQL | 17 (server and client) |
| Tomcat | 9.0 (`javax.servlet`) |
| Database / user / password | `labdb` / `student` / `student` |
| JDBC URL | `jdbc:postgresql://localhost:5432/labdb` |
| Port 5432 | PostgreSQL |
| Port 6080 | Desktop for GUI programs, password `vscode` |
| Port 8080 | Tomcat |

Keep all ports **private**. Run commands from the repository root unless stated.

Folders: `java/` programs, `dbms/` SQL files, `lib/` JDBC driver (not committed).

## Health check

```bash
java -version                  # 21
psql --version                 # 17
java java/Hello.java           # Java is working
java java/JdbcTest.java        # PostgreSQL 17...
psql -f dbms/lab01.sql         # lists Asha and Ravi
```

## Java

### Running programs
```bash
java java/Hello.java                       # single file, no compile step
javac -d out java/*.java && java -cp "out:$CLASSPATH" Hello   # several files
```
- File name must match the public class name.
- With `java File.java`, the class with `main` must come first in the file.
- "class already exists on the application class path" means a `.class` file is in the current folder. Delete it.
- If you pass `-cp`, it replaces `CLASSPATH`, so include `$CLASSPATH` as above.

### GUI (AWT, Swing, applets)
1. Run the program, e.g. `java java/Calculator.java`
2. Ports tab, open 6080, Connect, password `vscode`

Applets: `appletviewer` does not exist in Java 21. Deprecation warnings are expected. Add this to the applet class (here `Clock`), and keep that class first in the file:

```java
public static void main(String[] args) {
    javax.swing.JFrame f = new javax.swing.JFrame("Clock");
    Clock a = new Clock();
    f.add(a);
    f.setSize(400, 400);
    f.setDefaultCloseOperation(javax.swing.JFrame.EXIT_ON_CLOSE);
    f.setVisible(true);
    a.init();
    a.start();
}
```

### Servlets
Keep sources in `java/`. Use `@WebServlet("/visits")` on the class, so no `web.xml` is needed.

```bash
APP=$CATALINA_HOME/webapps/lab
mkdir -p $APP/WEB-INF/classes $APP/WEB-INF/lib
javac -d $APP/WEB-INF/classes java/VisitServlet.java
cp lib/postgresql.jar $APP/WEB-INF/lib/        # only if the servlet uses the database
$CATALINA_HOME/bin/startup.sh
```
Open port 8080 and add `/lab/visits` to the address.

- After recompiling, run `$CATALINA_HOME/bin/shutdown.sh`, then `startup.sh`.
- Errors are in `$CATALINA_HOME/logs/`.
- A rebuild wipes deployed apps. Compile them again.

### JNI
For a class `Native` with a `native` method and a C file `native.c`:
```bash
cd java
javac -h . Native.java
gcc -shared -fPIC -I$JAVA_HOME/include -I$JAVA_HOME/include/linux native.c -o libnative.so
java -Djava.library.path=. Native
```
Use `System.loadLibrary("native")` in the class.

### Other
- Bytecode and class file format: `javap -c -v ClassName`
- Security Manager demos: add `-Djava.security.manager=allow`

## PostgreSQL

```bash
psql                                   # interactive shell
psql -f dbms/lab02.sql                 # run a file
psql -v ON_ERROR_STOP=1 -f file.sql    # stop at first error
```

| Inside psql | Does |
|---|---|
| `\dt` | list tables |
| `\d student` | describe a table |
| `\dv`, `\df` | list views, functions |
| `\i dbms/lab01.sql` | run a file |
| `\timing` | show query time |
| `\q` | quit |

- End statements with `;`. A prompt ending in `-#` is waiting for it.
- Unquoted names become lowercase.
- Strings use single quotes. Double quotes are for names.
- Procedural code is **PL/pgSQL**, not Oracle PL/SQL.

```sql
DO $$
BEGIN
    FOR i IN 1..3 LOOP
        RAISE NOTICE 'row %', i;
    END LOOP;
END $$;
```

**Transactions and locks:** open two terminals, run `psql` in both, and start each with `BEGIN;`.

**Indexes:** compare `EXPLAIN ANALYZE SELECT ...` before and after. Small tables may ignore an index.

**Backup and restore** (restore into an empty database):
```bash
pg_dump --no-owner labdb > dbms/backup.sql
createdb restoretest && psql -d restoretest -f dbms/backup.sql
```

## Java with PostgreSQL (JDBC)
- See `java/JdbcTest.java`. The driver is already on `CLASSPATH`.
- Use `PreparedStatement` for user input.
- Use try-with-resources to close connections.
- For transactions: `con.setAutoCommit(false)`, then `commit()` or `rollback()`.
- Access, Oracle and SQL Server need different drivers and URLs.

## Troubleshooting

| Problem | Fix |
|---|---|
| `HeadlessException` or cannot open display | `echo $DISPLAY` should show `:1`. Rebuild if empty |
| `No suitable driver` | `ls lib` and `echo $CLASSPATH` |
| `package javax.servlet does not exist` | `ls $CATALINA_HOME/lib/servlet-api.jar` |
| `Connection refused` on 5432 | `pg_isready`, then rebuild |
| Port 8080 in use | Tomcat is already running: `shutdown.sh` |
| Recovery mode after rebuild | Command Palette, **Codespaces: View Creation Log** |

## Habits
- Commit and push after each lab. Database contents are not in Git, so keep your SQL in `dbms/`.
- Stop the Codespace when done: **Codespaces: Stop Current Codespace**.
- Student plan: 180 core-hours (about 90 hours on 2-core) and 20 GB-month storage.