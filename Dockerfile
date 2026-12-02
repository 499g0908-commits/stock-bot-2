# 容器每次啟動（含 docker compose restart / docker restart）都會用掛載進來的最新原始碼重新編譯，
# 編譯成功才換成新 jar；編譯失敗則沿用上一次成功的 jar，避免 bot 因一次寫壞就整個停擺。
FROM maven:3.9-eclipse-temurin-21
ENV TZ=Asia/Taipei
WORKDIR /app
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh
ENTRYPOINT ["docker-entrypoint.sh"]
