# Start with an official Golang image as the base
FROM golang:1.25-alpine

# Set the current working directory inside the container
WORKDIR /app

# Copy the Go source code into the container
COPY . .

# Install Go dependencies and build the app
RUN go mod tidy
RUN go build -o log-generator .

# Expose any ports if needed (optional)
EXPOSE 8080

# Run the app
CMD ["./log-generator"]