#!/bin/sh
# 啟動流程：複製主機上的 pom.xml + src → 編譯 → 成功就更新 /app/app.jar → 啟動
set -u
SRC=/src            # 主機專案目錄（唯讀掛載）
BUILD=/build        # 容器內的編譯目錄（不會弄髒主機的 target/）
JAR=/app/jar/app.jar

echo "[entrypoint] $(date '+%F %T') 開始編譯最新原始碼..."
rm -rf "$BUILD" && mkdir -p "$BUILD" /app/jar
cp "$SRC/pom.xml" "$BUILD/" && cp -r "$SRC/src" "$BUILD/src"

# SKIP_TESTS=false 可在啟動時跑測試（較慢）
if (cd "$BUILD" && mvn -q -B package -DskipTests="${SKIP_TESTS:-true}"); then
  cp "$BUILD"/target/stock-bot-*.jar "$JAR"
  echo "[entrypoint] $(date '+%F %T') 編譯成功，使用新版 jar"
elif [ -f "$JAR" ]; then
  echo "[entrypoint] !!! 編譯失敗，沿用上一次成功的 jar（$(date -r "$JAR" '+%F %T') 編譯）"
else
  echo "[entrypoint] !!! 編譯失敗且沒有可用的舊 jar，結束" ; exit 1
fi

exec java -XX:MaxRAMPercentage=75 -jar "$JAR"
