# Voice-to-Text Chatbot

A React-based chatbot application with voice recognition capabilities, speech synthesis, and Docker containerization support. Built with TypeScript and Bootstrap for a modern, responsive user interface.

## Features

- 🎤 **Voice Recognition** - Speak to the chatbot using Web Speech API
- 🔊 **Text-to-Speech** - Bot responses are read aloud automatically
- 💬 **Interactive Chat Interface** - Clean, Bootstrap-styled chat UI
- 🐳 **Docker Ready** - Multiple containerization options for development and deployment
- 🌐 **Multi-Platform Support** - ARM64 for local development, AMD64 for server deployment
- 📱 **Responsive Design** - Works on desktop and mobile devices

## Tech Stack

- **Frontend**: React 18 with TypeScript
- **Styling**: Bootstrap 5
- **Voice Features**: Web Speech API (SpeechRecognition & SpeechSynthesis)
- **HTTP Client**: Axios for API communication
- **Build Tool**: Create React App
- **Containerization**: Docker with Nginx
- **Deployment**: Multi-platform Docker images

## Project Structure

```
chatbot/
├── src/
│   ├── components/
│   │   └── ChatBox.jsx          # Main chat interface component
│   ├── hooks/
│   │   └── useSpeechRecognition.ts  # Custom hook for voice recognition
│   ├── App.tsx                  # Main application component
│   ├── App.css                  # Application styles
│   ├── index.tsx               # Application entry point
│   ├── index.css              # Global styles
│   ├── logo.svg               # React logo
│   └── react-app-env.d.ts     # TypeScript environment definitions
├── public/
│   ├── index.html             # HTML template
│   ├── favicon.ico            # Site favicon
│   ├── logo192.png            # PWA icon (192x192)
│   ├── logo512.png            # PWA icon (512x512)
│   ├── manifest.json          # PWA manifest
│   └── robots.txt             # Search engine directives
├── Dockerfile                 # Multi-stage Docker build configuration
├── nginx.conf                # Nginx web server configuration
├── package.json              # Node.js dependencies and scripts
├── tsconfig.json             # TypeScript compiler configuration
├── build-dual.sh             # Multi-platform Docker build script
├── quick-push.sh             # Quick Docker Hub push utility
└── README.md                 # Project documentation (this file)
```

## Quick Start

### Prerequisites

- Node.js 18+ 
- npm or yarn
- Docker (for containerization)

### Development Setup

1. **Clone and install dependencies:**
   ```bash
   git clone <repository-url>
   cd chatbot
   npm install
   ```

2. **Start development server:**
   ```bash
   npm start
   ```
   Open [http://localhost:3000](http://localhost:3000) to view the app.

3. **Build for production:**
   ```bash
   npm run build
   ```

## Docker Deployment

This project includes multiple Docker build scripts optimized for different scenarios:

### 🚀 Quick Start with Docker

**Build and run locally (recommended for development):**
```bash
./build-dual.sh --local --run
```

**Build and push to Docker Hub:**
```bash
./build-dual.sh --remote --push
```

**Build both versions (local + registry):**
```bash
./build-dual.sh --both --push --run
```

### 📋 Docker Scripts Overview

| Script | Purpose | Best For |
|--------|---------|----------|
| `build-dual.sh` | Multi-platform builds (ARM64 + AMD64) with comprehensive options | Complete workflow - recommended for all scenarios |
| `quick-push.sh` | Fast push of existing images to Docker Hub | Quick deployments when image already exists |

### 🔧 Platform-Specific Builds

**For Apple Silicon Macs (local development):**
```bash
# Fast ARM64 build optimized for your Mac
./build-dual.sh --local --run --port 3000
```

**For Linux Servers (production deployment):**
```bash
# AMD64 build for server compatibility (required by most registries)
./build-dual.sh --remote --push -r yourusername
```

**Platform Error Fix:**
If you encounter "invalid platform" errors when pushing to registry, always use the `--remote` flag which builds AMD64 images compatible with Docker registries:
```bash
./build-dual.sh --remote --push  # Builds linux/amd64 for registry compatibility
```

### 🌐 Manual Docker Commands

```bash
# Build local image (will use host platform - ARM64 on Apple Silicon)
docker build -t chatbot:latest .

# Build for specific platform (recommended for registry push)
docker build --platform linux/amd64 -t chatbot:latest .

# Run container
docker run -d -p 3000:80 --name chatbot chatbot:latest

# Push to Docker Hub (ensure AMD64 platform)
docker tag chatbot:latest yourusername/chatbot:latest
docker push yourusername/chatbot:latest
```

## Configuration

### Environment Variables

Create a `.env` file in the root directory:

```env
# API Configuration
REACT_APP_API_URL=https://your-backend-api.com
REACT_APP_CHAT_ENDPOINT=/chat

# Development Settings
REACT_APP_ENV=development
PORT=3000

# Production Settings (for Docker builds)
GENERATE_SOURCEMAP=false
```

### API Integration

The chatbot communicates with a backend API. Update the API URL in `src/components/ChatBox.jsx`:

```javascript
const API_URL = process.env.REACT_APP_API_URL || 'https://your-api-endpoint.com';
```

## Voice Features

### Speech Recognition
- Click the microphone button to start voice input
- Speak clearly and the text will appear in the input field
- Supports continuous listening mode
- Handles multiple languages (browser dependent)

### Text-to-Speech
- Bot responses are automatically spoken aloud
- Uses browser's built-in speech synthesis
- Configurable voice settings
- Can be disabled in user preferences

## Available Scripts

### Development

```bash
npm start          # Start development server
npm test           # Run test suite
npm run build      # Create production build
npm run eject      # Eject from Create React App (one-way)
```

### Docker Operations

```bash
# Multi-platform builds (recommended)
./build-dual.sh --help              # Show all available options
./build-dual.sh --local             # Build for Apple Silicon Mac (ARM64)
./build-dual.sh --remote            # Build for Linux servers (AMD64)
./build-dual.sh --both              # Build both platforms
./build-dual.sh --both --push --run # Complete workflow: build both, push remote, run local

# Quick operations for existing images
./quick-push.sh                     # Push existing local image to Docker Hub
./quick-push.sh username tag        # Push with custom Docker Hub username/tag

# Advanced options
./build-dual.sh --remote --push --no-cache    # Fresh build without cache
./build-dual.sh --local --run --port 8080     # Run on custom port
./build-dual.sh --both --push --verbose       # Detailed build output
```

## Deployment Options

### 1. Static Hosting (Netlify, Vercel, etc.)
```bash
npm run build
# Deploy the 'build' folder
```

### 2. Docker Container
```bash
# For local testing
./build-dual.sh --local --run

# For production server
./build-dual.sh --remote --push
docker pull yourusername/chatbot:latest
docker run -d -p 80:80 yourusername/chatbot:latest
```

### 3. Kubernetes
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: chatbot
spec:
  replicas: 3
  selector:
    matchLabels:
      app: chatbot
  template:
    metadata:
      labels:
        app: chatbot
    spec:
      containers:
      - name: chatbot
        image: yourusername/chatbot:latest
        ports:
        - containerPort: 80
```

## Browser Compatibility

| Feature | Chrome | Firefox | Safari | Edge |
|---------|--------|---------|--------|------|
| Voice Recognition | ✅ | ✅ | ⚠️ | ✅ |
| Text-to-Speech | ✅ | ✅ | ✅ | ✅ |
| Responsive UI | ✅ | ✅ | ✅ | ✅ |

⚠️ Safari has limited Web Speech API support

## Troubleshooting

### Common Issues

**Voice recognition not working:**
- Ensure microphone permissions are granted in browser
- Check if browser supports Web Speech API
- Try using HTTPS (required for microphone access in production)
- Test in Chrome/Edge for best compatibility

**Docker platform errors ("invalid platform"):**
- Use `./build-dual.sh --remote --push` for registry compatibility
- Docker registries typically require linux/amd64 platform
- Local ARM64 images (Apple Silicon) won't work on most registries
- Always build with `--remote` flag for production deployments

**Docker build fails:**
- Check Docker is running: `docker info`
- For Apple Silicon: Use `--local` flag for ARM64 builds
- For servers/registry: Use `--remote` flag for AMD64 builds
- Clear Docker cache: `docker system prune -f`

**API connection errors:**
- Verify backend API is running and accessible
- Check CORS configuration on backend server
- Update API URL in environment variables or ChatBox.jsx
- Ensure API endpoint accepts requests from your domain

**Port conflicts:**
- Use `--port` flag to specify different port: `./build-dual.sh --local --run --port 8080`
- Check what's using the port: `lsof -i :3000`
- Stop conflicting services or choose different port

### Build Issues

```bash
# Clear Docker cache and rebuild
docker system prune -f
./build-dual.sh --both --no-cache

# Check detailed build logs
./build-dual.sh --both --verbose

# Test specific platform
./build-dual.sh --local --run    # Test ARM64 build
./build-dual.sh --remote --push  # Test AMD64 build

# Debug container issues
docker logs container-name       # Check container logs
docker exec -it container-name sh  # Access container shell
```

## Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature-name`
3. Make your changes
4. Test with: `npm test` and `./build-dual.sh --local --run`
5. Commit changes: `git commit -m "Add feature"`
6. Push to branch: `git push origin feature-name`
7. Create a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

- 📖 Documentation: Check this README and inline code comments
- 🐛 Issues: Open an issue on GitHub
- 💬 Discussions: Use GitHub Discussions for questions
- 📧 Contact: [Your contact information]

---

Built with ❤️ using React, TypeScript, and Docker
