
# Use Node.js 22
FROM node:22.21.1-slim

WORKDIR /app

# Install tools required for native Node.js dependencies
RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y \
    build-essential \
    node-gyp \
    pkg-config \
    python-is-python3 && \
    rm -rf /var/lib/apt/lists/*

# Install root dependencies
COPY package.json ./
RUN npm install --include=dev

# Install frontend dependencies, including TypeScript and Vite
COPY client/package*.json ./client/
RUN npm install --prefix ./client --include=dev

# Install backend dependencies
COPY server/package*.json ./server/
RUN npm install --prefix ./server --include=dev

# Copy application source
COPY . .

# Build React/Vite frontend
RUN cd client && npm run build

# Production configuration
ENV NODE_ENV=production
ENV PORT=8080

EXPOSE 8080

# Start backend
CMD ["node", "server/src/server.js"]
