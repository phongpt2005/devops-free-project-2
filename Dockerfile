FROM node:22-alpine AS builder
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production
COPY . .

FROM node:22-alpine
# Vá các gói hệ điều hành Alpine đã có bản sửa lỗi
RUN apk upgrade --no-cache
# Runtime chỉ cần node: gỡ npm/npx/corepack để loại bỏ các thư viện đi kèm (tar, ...) mà Trivy báo lỗ hổng
RUN rm -rf /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/corepack \
           /usr/local/bin/npm /usr/local/bin/npx /usr/local/bin/corepack
WORKDIR /app
COPY --from=builder --chown=node:node /app .
USER node
EXPOSE 3000
CMD ["node", "app.js"]