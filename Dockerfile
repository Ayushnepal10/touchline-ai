FROM node:22-alpine
WORKDIR /app
COPY package.json ./
COPY dist ./dist
COPY server ./server
RUN chown -R node:node /app
USER node
ENV PORT=8080
EXPOSE 8080
CMD ["node","server/index.js"]
