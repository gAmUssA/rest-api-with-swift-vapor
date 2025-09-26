# Multi-stage build for Vapor REST API
# Build stage
FROM swift:5.9-jammy as build

# Set working directory
WORKDIR /build

# Copy Package files first for dependency caching
COPY ./Package*.swift ./

# Resolve dependencies
RUN swift package resolve

# Copy source code
COPY . .

# Build the application
RUN swift build --product App -c release

# Runtime stage - use Swift runtime image
FROM swift:5.9-jammy-slim as runtime

# Install runtime dependencies
RUN export DEBIAN_FRONTEND=noninteractive DEBCONF_NONINTERACTIVE_SEEN=true \
    && apt-get -q update \
    && apt-get -q dist-upgrade -y \
    && apt-get -q install -y \
      ca-certificates \
      tzdata \
      curl \
    && rm -rf /var/lib/apt/lists/*

# Create vapor user
RUN useradd --user-group --create-home --system --skel /dev/null --home-dir /app vapor

# Switch to vapor user directory
WORKDIR /app

# Copy built application from build stage
COPY --from=build --chown=vapor:vapor /build/.build/release/App ./

# Switch to vapor user
USER vapor:vapor

# Expose default Vapor port
EXPOSE 8080

# Set default environment
ENV LOG_LEVEL=info

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
    CMD curl -f http://localhost:8080/health || exit 1

# Run the application
ENTRYPOINT ["./App"]