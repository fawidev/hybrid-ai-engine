# 🚀 Hybrid AI Engine

> **High-Performance AI Image Processing Pipeline**  
> Elixir Gateway + Python AI Workers showcasing 20x performance improvement

## 📋 About Project

**Goal**: Demonstrate hybrid architecture combining Elixir's concurrency with Python's AI processing power for enterprise-level performance and real-time monitoring.

**Architecture**: Elixir Phoenix gateway orchestrates Python FastAPI workers with LiveView dashboard for real-time monitoring.

## 📦 Prerequisites & Installation

### **Install Required Tools (using asdf)**
```bash
# Install asdf version manager
git clone https://github.com/asdf-vm/asdf.git ~/.asdf --branch v0.14.0

# Add plugins and install versions
asdf plugin add erlang
asdf plugin add elixir  
asdf plugin add python
asdf plugin add nodejs

asdf install erlang 27.3.4
asdf install elixir 1.15.4
asdf install python 3.9.6
asdf install nodejs 18.20.8
```

### **Install PostgreSQL**
```bash
# macOS
brew install postgresql@15
brew services start postgresql@15

# Or using Docker
docker run --name postgres -e POSTGRES_PASSWORD=postgres -p 5432:5432 -d postgres:15
```

### **Install Docker (Optional)**
Download Docker Desktop from https://docker.com

## 🚀 Quick Setup

### **1. Clone & Install**
```bash
git clone https://github.com/fawidev/hybrid-ai-engine.git
cd hybrid-ai-engine

# Set versions (if using asdf)
asdf install
```

### **2. Setup Elixir Gateway**
```bash
cd elixir_gateway
mix deps.get
mix ecto.create
```

### **3. Setup Python Workers**
```bash
cd ../python_workers
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

## ▶️ Start Services

**Terminal 1 - Python Workers:**
```bash
cd python_workers
source venv/bin/activate
python src/main.py
```

**Terminal 2 - Elixir Gateway:**
```bash
cd elixir_gateway
mix phx.server
```

## 🌐 Access Points

- **Dashboard**: http://localhost:4000
- **API Health**: http://localhost:4000/api/workers/health  
- **Python API**: http://localhost:8000/docs

## 🐳 Docker Setup (Alternative)

```bash
# Start all services
docker-compose up -d

# View logs
docker-compose logs -f

# Stop services
docker-compose down
```

## 🧪 Test APIs

```bash
# Health check
curl http://localhost:4000/api/workers/health

# Process image
curl -X POST -F "file=@image.jpg" http://localhost:4000/api/process/single
```

---

**Built by [Fawad](https://github.com/fawidev)** - Senior Elixir Engineer  
*Portfolio showcase of hybrid architecture & performance engineering*