# Adapted from upstream master's Dockerfile for pin 530ed15 (v0.7.2 / Crystal 0.34.0).
# Changes vs master: builder image 1.16→0.34.0; drop --frozen (not implemented in
# shards 0.10.0); PORT default 7001→3000. All build flags kept: shards 0.10.0 forwards
# every `-`-prefixed argument straight to `crystal build`, and crystal 0.34.0 supports
# --release, --no-debug, --static and --progress (verified against both sources).
FROM crystallang/crystal:0.34.0 AS builder

ARG APP_ENV=production
ENV KEMAL_ENV=${APP_ENV}

WORKDIR /build

COPY shard.yml shard.lock ./
RUN echo "KEMAL_ENV=${APP_ENV}" >> .env && \
    shards install --production

COPY . .
RUN shards build --production --release --no-debug --static --progress

FROM debian:buster-slim AS production

ARG APP_ENV=production
ARG PORT=3000
ENV KEMAL_ENV=${APP_ENV}
ENV PORT=${PORT}

WORKDIR /app

STOPSIGNAL SIGQUIT

COPY --from=builder /build/bin/mpngin .

RUN useradd -m app-user && \
    chown -R app-user /home/app-user && \
    echo "PORT=${PORT}" >> .env && \
    echo "KEMAL_ENV=${KEMAL_ENV}" >> .env && \
    chown -R app-user /app;

USER app-user

EXPOSE ${PORT}

ENTRYPOINT ["./mpngin"]
CMD ["./mpngin"]
