#Stage1: Build Stage
FROM node:20-alpine AS builder
#Working Directory
WORKDIR /app
#Copy package files
COPY package*.json ./
#Install dependencies
RUN npm ci
#Copy application source code
COPY . .
#Build application
RUN npm run build

#Stage2: Runtime Stage
FROM node:20-alpine
#Working Directory
WORKDIR /app
#Copy built application from builder stage
COPY --from=builder /app .
#Create non-root user
RUN addgroup -S appgroup && adduser -S appuser -G appgroup
#Switch to non-root user
USER appuser
#Expose application port
EXPOSE 3000
#Start application
CMD ["npm", "run", "start"]
