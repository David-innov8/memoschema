# Build stage: compile a static Go binary
FROM golang:1.22-alpine AS build
WORKDIR /src
COPY go.mod ./
COPY . .
RUN CGO_ENABLED=0 go build -o /signoff ./cmd/signoff

# Run stage: tiny image, just the binary
FROM alpine:3.20
RUN apk add --no-cache ca-certificates wget
COPY --from=build /signoff /signoff
EXPOSE 8080
CMD ["/signoff"]
