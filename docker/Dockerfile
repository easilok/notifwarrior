# Stage 1: build the binary
FROM debian:bookworm-slim AS builder

RUN apt-get update && \
    apt-get install -y sbcl curl openssl ca-certificates && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /build

COPY . .

# Download Quicklisp installer
RUN curl -O https://beta.quicklisp.org/quicklisp.lisp

# Build the binary
RUN sbcl --no-userinit --no-sysinit --non-interactive \
         --load release.lisp

# Stage 2: build the binary
FROM scratch as binary

COPY --from=builder /build/notifwarrior /

# Stage 3: Build taskwarrior binary
FROM rust:1.88.0-slim-bookworm as taskwarrior

# Install runtime dependencies (libcrypto, CA certificates for HTTPS)
RUN apt-get update && \
    apt-get install -y gcc uuid-dev clang cmake && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /build

ADD https://github.com/GothenburgBitFactory/taskwarrior/releases/download/v3.4.1/task-3.4.1.tar.gz /build

RUN tar -xf task-3.4.1.tar.gz

RUN cd task-3.4.1 && \
    cmake -S . -B build -DCMAKE_BUILD_TYPE=Release && \
    cmake --build build && \
    cmake --install build

# Stage 4: Run application with taskwarrior
FROM debian:bookworm-slim as deploy

RUN apt-get update && \
    apt-get install -y openssl ca-certificates libc6 && \
    rm -rf /var/lib/apt/lists/*

COPY --from=builder /build/notifwarrior /usr/local/bin/notifwarrior
COPY --from=taskwarrior /usr/local/bin/task /usr/local/bin/task

VOLUME [ "/config" "/tasks" ]

CMD [ "notifwarrior" ]
