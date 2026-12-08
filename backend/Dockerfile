# Build stage: compile the release binary.
FROM rust:1-slim-trixie AS build
WORKDIR /app
COPY Cargo.toml Cargo.lock ./
COPY src ./src
COPY migrations ./migrations
RUN cargo build --release --locked

# Runtime stage: minimal image without shell, running as a non-root user.
FROM gcr.io/distroless/cc-debian13:nonroot
COPY --from=build /app/target/release/gym101-backend /gym101-backend
EXPOSE 8080
ENTRYPOINT ["/gym101-backend"]
