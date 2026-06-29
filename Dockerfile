# =====================
# Stage 1: Backend Buid
# =====================

FROM node:18 AS backend-build

WORKDIR /app/backend

COPY backend/package*.json ./

# Overrriding instruction in npmrc

RUN npm config set ignore-scripts false && npm install

COPY backend/src/ ./src

# ======================
# Stage 2: Frontend Buid
# ======================

FROM  node:18-slim AS frontend-build

WORKDIR /app/client

COPY client/package*.json ./

RUN npm install

COPY client/ .

RUN npm run build

# ===================
# Stage 3: Production
# ===================

FROM node:18-slim AS final

WORKDIR /app

COPY --from=backend-build /app/backend ./backend

COPY --from=frontend-build /app/client/dist ./backend/src/static

WORKDIR /app/backend

EXPOSE 3000

CMD ["node", "src/index.js"]

# ==================================================================================
# To run the container use this command: docker run -p 3000:3000 todo-app-production
# ==================================================================================