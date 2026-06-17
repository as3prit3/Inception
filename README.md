# Inception

Docker has revolutionized software development by solving the "it works on my machine" problem. It packages applications with all their dependencies, ensuring they run consistently across any environment.

In the 42 Network's **Inception** project, you'll learn Docker by building a multi-service infrastructure from scratch. This README will first cover Docker's core concepts—what containers are, why we need them, and how they work. Then, you'll apply this knowledge to implement the Inception project step by step.

By the end, you'll have hands-on experience with containerization, Docker Compose, and service orchestration—essential skills for modern development.

For more detailed information about the project requirements, take a look at [subject](https://cdn.intra.42.fr/pdf/pdf/170536/en.subject.pdf).

---

## Table of Contents

* [Description](#description)
* [Docker Fundamentals](#docker-fundamentals)
  * [What is Docker?](#what-is-docker)
  * [Virtual Machines vs Docker](#virtual-machines-vs-docker)
  * [Docker in Action](#docker-in-action)
  * [What is Docker Hub?](#what-is-docker-hub)
  * [Docker Architecture](#docker-architecture)
  * [Docker Workflow](#docker-workflow)
    * [Dockerfile](#dockerfile)
    * [Docker Images](#docker-images)
    * [Docker Containers](#docker-containers)
    * [Docker Registry](#docker-registry)
  * [Docker Networking](#docker-networking)
  * [Docker Volumes](#docker-volumes)
  * [Docker Compose](#docker-compose)
* [Inception](#Inception)
  * [Mandatory](#Mandatory)
    * [Nginx](#Nginx)
       * [What is Nginx](#What-is-Nginx)
       * [What is FastCGI](#What-is-FastCGI)
       * [Nginx Dockerfile](#Nginx-Dockerfile)
       * [Nginx Configuration](#Nginx-Configuration)
    * [Wordpress](#Wordpress)
       * [What is Wordpress](#What-is-Wordpress)
       * [Wordpress Dockerfile](#Wordpress-Dockerfile)
       * [Wordpress Configuration](#Wordpress-Configuration)
    * [Mariadb](#Mariadb)
      * [What is Mariadb](#What-is-Mariadb)
      * [Mariadb Dockerfile](#Mariadb-Dockerfile)
      * [Mariadb Script](#Mariadb-Script)
---

### What is Docker?

Imagine you and your teammate are working on the same web application. On your computer (maybe Windows), everything works fine. But when your teammate (using Mac) tries to run it, they get errors because they have a different version of Python installed, or they're missing some system libraries. This is the classic "it works on my machine" problem.

**Docker is a containerization platform that packages applications with all their dependencies into standardized, portable containers.** These containers include everything needed to run the application—code, runtime, libraries, and system tools—ensuring it runs consistently across any environment.

Think of a Docker container like a shipping container: just as shipping containers standardized how goods are transported regardless of what's inside, Docker containers standardize how applications are deployed regardless of the underlying infrastructure.

<div align="center">
  <img src="image/docker-thumb.jpg" alt="Docker Container Analogy" width="600">
  <br>
</div>

### Virtual Machines vs Docker

**Virtual Machines (VMs)** - Left Side:
- Each VM (VM1, VM2, VM3) runs a complete **Guest OS** (Mac, Windows, Linux)
- Every VM includes its own **bin/lib** (libraries and binaries)
- Each VM runs its **App** on top of the Guest OS
- All VMs sit on a **Hypervisor** layer that virtualizes the hardware
- The Hypervisor runs on the **Host OS**
- Everything runs on physical **Hardware** (CPU, RAM, Disk, Network)
- **Size:** Gigabytes per VM because each includes a full operating system

**Docker Containers** - Right Side:
- Each **Container** (1, 2, 3) only packages the **App** and its **bin/lib** dependencies
- All containers share the same **Host OS + Docker Engine**
- No Guest OS needed - containers run directly on the host kernel
- Docker Engine manages all containers on the same physical **Hardware**
- **Size:** Megabytes per container because they only include the app and dependencies

<div align="center">
  <img src="image/shapes at 25-10-09 13.09.09.png" alt="Docker Container Analogy" width="600">
  <br>
</div>

**The Key Difference:**
- **VMs:** Virtualize hardware → Need full OS per application → Heavy (GB) and slow
- **Docker:** Virtualizes OS → Share host kernel → Lightweight (MB) and fast

Notice the size comparison on the diagram: VMs stack is measured in **GB**, while containers are measured in **MB**. That's why you can run dozens of containers on the same machine that would struggle with just a few VMs.

### Docker in action
Let's see how Docker works in a real development scenario:

1. **Developer writes code** - You build your application in Python, C++, Node.js, or any language
2. **Create a Dockerfile** - Define how your app should run (dependencies, environment, commands)
3. **Build an image** - Docker reads the Dockerfile and packages everything into an image
4. **Run a container** - Start your application from the image
5. **Share via Docker Hub** - Push your image so teammates can pull and run it instantly

**The benefit?** Your teammate doesn't need to install Python, configure libraries, or worry about their OS. They just run your container, and it works exactly like it does on your machine.

<div align="center">
  <img src="image/docker_in_action.png" alt="Docker Container Analogy" width="600">
  <br>
</div>

### What is Docker Hub?

**Docker Hub is the official registry for Docker images**—think of it as GitHub for Docker containers. It's a cloud-based repository where you can:

- **Find pre-built images**: Official images for databases (MySQL, PostgreSQL), web servers (NGINX, Apache), programming languages (Python, Node.js), and more
- **Store your own images**: Push your custom images to share with your team or make them public
- **Version control**: Tag different versions of your images (v1.0, v2.0, latest)

**Example:** Instead of manually installing and configuring NGINX, you can pull the official image:
```bash
docker pull nginx
```

<div align="center">
  <img src="image/docker_hub.png" alt="Docker Container Analogy" width="600">
  <br>
</div>

### Docker Architecture

Docker uses a **client-server architecture** with three main components that work together:

<div align="center">
  <img src="image/docker_architecture.png" alt="Docker Container Analogy" width="600">
  <br>
</div>

#### 1. Docker Client (CLI)

The **Docker Client** is the interface where you interact with Docker through commands:
- `docker build` - Build an image from a Dockerfile
- `docker run` - Create and start a container
- `docker pull` - Download an image from Docker Hub
- `docker push` - Upload an image to Docker Hub
- `docker stop`, `docker start`, `docker rm` - Manage containers

When you type a command, the client sends it to the Docker Daemon via REST API.

#### 2. Docker Daemon (dockerd)

The **Docker Daemon** is the background service that does the actual work:
- Builds images from Dockerfiles
- Creates and manages containers
- Manages networks and volumes
- Pulls images from Docker Hub
- Pushes images to Docker Hub

The daemon listens for commands from the Docker Client and executes them. It's the brain behind Docker operations.

#### 3. Docker Registry (Docker Hub)

The **Docker Registry** is where Docker images are stored and distributed:
- **Docker Hub** is the default public registry
- Stores official images (nginx, mysql, python, etc.)
- Stores your custom images
- You can also host private registries

#### 4. Linux Kernel & Container Isolation

**Understanding the difference:** Unlike virtual machines that run a complete operating system, containers don't have their own kernel. They share the host's Linux kernel and use special kernel features to isolate processes and resources from each other.

Think of it like apartments in a building: all apartments share the same foundation (kernel), but each has its own isolated space, utilities, resources, and interior layout (filesystem).

Docker leverages **Linux kernel features** to achieve this isolation:

**Namespaces** - Create isolated views for each container:
- **PID (Process ID)**: Each container sees only its own processes
- **Network**: Each container has its own IP address and ports
- **Mount**: Each container has its own isolated filesystem
- **UTS**: Each container has its own hostname
- **IPC**: Isolates communication between processes
- **User**: Maps container users to host users safely

**Control Groups (cgroups)** - Limit and control resources:
- CPU usage - Prevent one container from hogging the CPU
- Memory limits - Set maximum RAM per container
- Disk I/O - Control read/write speeds
- Network bandwidth - Manage network usage

**Why this matters:** Because containers share the kernel instead of running their own OS, they're incredibly lightweight (megabytes vs gigabytes) and start instantly (seconds vs minutes). Yet they're still isolated and secure—each with its own filesystem, processes, and network.

### Docker Workflow

Now let's walk through the complete Docker workflow—from writing code to running containers. Understanding this process is essential for working with Docker effectively.

The Docker workflow follows these steps:

1. **Write your application** (Python, C++, Node.js, etc.)
2. **Create a Dockerfile** (define how to build the image)
3. **Build a Docker image** (`docker build`)
4. **Push image to registry** (`docker push` - optional, for sharing)
5. **Pull image from registry** (`docker pull` - if needed)
6. **Run a container** (`docker run`)

Let's explore each component in detail:

---

#### Dockerfile

As a developer, you write your application in any programming language—Python, C, C++, Node.js, or whatever fits your needs. But your application doesn't run alone; it needs dependencies, libraries, a runtime, and configurations.

**A Dockerfile is a text file with instructions for building a Docker image.** It tells Docker:
- What base system to use (Ubuntu, Alpine, Python, etc.)
- What dependencies to install
- How to copy your code
- What commands to run
- How to start your application

Think of it as a recipe that Docker follows step-by-step to package your application.

**Example Dockerfile:**
```dockerfile
# Use Python 3.9 as base image
FROM python:3.9

# Set working directory
WORKDIR /app

# Copy application code
COPY . /app

# Install dependencies
RUN pip install -r requirements.txt

# Expose port
EXPOSE 5000

# Define startup command
CMD ["python", "app.py"]
```
#### Docker Images

**A Docker image** is a read-only template that contains everything needed to run an application. Once you write your Dockerfile, you build it into an image  using:

<div align="center">
  <img src="image/build_image.png" alt="Docker Container Analogy" width="600">
  <br>
</div>

Docker images are lightweight because they use a layered filesystem. Instead of copying entire operating systems, Docker builds images in layers, where each layer represents a specific change or instruction in the Dockerfile. Think of it like building a lasagna.

**The layering process:**

1. **`FROM python:3.9`** → **Layer 1 (Base)**: Downloads the Python 3.9 image (which itself contains multiple layers: base OS + Python runtime)
2. **`WORKDIR /app`** → **Layer 2**: Creates the `/app` directory in the filesystem
3. **`COPY . /app`** → **Layer 3**: Copies your application code into the image
4. **`RUN pip install -r requirements.txt`** → **Layer 4**: Installs Python dependencies and saves the changes
5. **`EXPOSE 5000`** → **Metadata**: Documents which port the container will listen on (doesn't create a filesystem layer)
6. **`CMD ["python", "app.py"]`** → **Metadata**: Defines the default command to run when container starts

Each layer is **cached and reusable**. If you only change your application code and rebuild, Docker only recreates Layer 3 and beyond—it reuses the base Python image and cached dependency layer. This makes rebuilds incredibly fast.

#### Docker Containers

**A Docker container is a running instance of a Docker image.** While an image is a read-only template, a container is the actual execution environment where your application runs.

Think of it this way:
- **Image** = A recipe or blueprint (static, read-only)
- **Container** = The actual dish you cooked from that recipe (active, running)

You can create multiple containers from the same image, just like you can bake multiple cakes from the same recipe.

To create and start a container from an image:

<div align="center">
  <img src="image/docker_container.png" alt="Docker Container Analogy" width="600">
  <br>
</div>


#### Docker registry

Docker Hub allows developers to share images publicly or privately.

**Example:** Think of Docker Hub like an app store — developers upload their apps (Docker images) there, and anyone can download and use them on their own device

**Pushing an image to docker hub**
```bash
docker push username/myapp
```

**Pulling an image from docker hub**
```bash
docker pull nginx
```

### Docker Networking

**Docker networking allows containers to communicate with each other and with the outside world.** By default, containers are isolated, but Docker provides networking capabilities to connect them securely and efficiently.

When you run multiple services (like a web server, database, and application), they need to talk to each other. Docker networks make this possible while maintaining isolation and security.

Docker provides several network drivers, each suited for different use cases:

---

### 1. Bridge Network (Default)

**What it is:** The default network driver. Containers on the same bridge network can communicate with each other using container names or IP addresses.

Think of it like **apartments in the same building**. Each apartment (container) has its own space and door number (port), but they share the same building (bridge network) and can visit each other using apartment numbers (container names).

**Important:** Containers can communicate with each other inside the building, but they **cannot communicate with the outside world** unless you explicitly allow it. It's like opening a door to the street—you use port mapping (`-p`) to expose a container's port to the host.


When you install Docker, it automatically creates a default bridge network. You can see it by running:
```bash
docker network ls
```

**Output:**
<div align="center">
  <img src="image/docker_network_ls.png" alt="Docker Container Analogy" width="600">
  <br>
</div>

### 2. Host Network

**What it is:** The container shares the host's network directly—no isolation.

Like living directly in the building's lobby. You have direct access to the main entrance and street (host network), but you have no private space. Everyone sees you, and you see everything.

### 3. None Network

**What it is:**  Completely disables networking—no network interfaces except loopback.

Like a sealed storage room with no doors or windows. You can work inside with your files, but you can't communicate with anyone outside.

**Use case:** Security-sensitive tasks that don't need network access.


### 4. Overlay Network

**What it is:** Connects containers across multiple Docker hosts (used in Docker Swarm/clusters).

Like apartment buildings in different cities connected by a private tunnel. Residents in Building A (Host 1) can visit residents in Building B (Host 2) through the tunnel, even though they're far apart.

**Use case:** Distributed applications across multiple servers.

### Docker Volumes

**Imagine you're playing a video game on a gaming console (your Docker container).** You spend hours building an amazing world, completing quests, and leveling up your character. Then you turn off the console and remove the game disc. **Poof!** All your progress is gone.

That's how Docker containers work by default—any data inside them disappears when the container stops or gets removed.

**But what if you had a memory card?** You could save your game progress there, and no matter how many times you restart or even switch consoles, your save file is safe. **That's exactly what Docker Volumes do!** They're like external memory cards that store your container's important data permanently.

**Without volumes:**
```bash
docker run --name game minecraft:latest
# Play, build, create...
docker rm game
# Everything is LOST! 💀
```

**With volumes:**
```bash
docker run --name game -v minecraft-world:/data minecraft:latest
# Play, build, create...
docker rm game
# Your world is SAVED! ✅

docker run --name game-new -v minecraft-world:/data minecraft:latest
# Load the same world and continue playing!
```

---

**Why Docker Volumes Matter**

Containers are **temporary by design**. This is great for apps, but terrible for data:
- **Databases** need to keep data
- **Logs** need to be saved
- **Configuration files** need to persist
- **User uploads** can't disappear

Volumes ensure your important data survives container restarts, updates, and deletions.

<div align="center">
  <img src="image/docker_volume.png" alt="Docker Container Analogy" width="600">
  <br>
</div>


### Docker Compose
**What is Docker Compose?**

Docker alone can run individual containers. But in Inception, you need multiple containers that work together

Docker Compose helps you define multiple containers in one place and run them all with a single command.

Think of Docker compose as a **bleuprint**
- Instead of starting each container manually, you write everything in one file(docker-compose.yml)
- Then, you run one command, and all services start together.

---

### Mandatory
The mandatory part of the Inception project focuses on setting up a complete web hosting environment using Docker and Docker Compose. You’ll create three main services:

**Nginx** - Web Server

**WordPress**- The actual website,

**MariaDB** The database(Where website data is stored).

These services will run inside seperate containers but will still communicate with each other


#### Nginx:

##### What is Nginx?

Nginx is a high-performance web server and reverse proxy that can efficiently handle a large number of simultaneous HTTP requests. It's designed for speed, stability, and scalability, making it ideal for serving web content, load balancing, and managing traffic between clients and servers.
In the context of the Inception project, Nginx acts as the entry point for all visitor requests to your website. It receives incoming traffic and intelligently routes it to your WordPress application.


---

**How Nginx works in the Inception project**

To understand Nginx's role, let's trace the journey of a visitor's request through your three-container system:

**Step 1: Visitor Initiates a Request**
- A visitor opens their browser and types your website address (e.g., hhadhadi.42.fr)
- Their browser sends an HTTPS request across the internet

**Step 2: Nginx Receives the Request**
- Your Nginx container is the first to receive this incoming request
- Nginx listens on port 443 (for HTTPS/SSL)
- Nginx acts as a reverse proxy, meaning it receives client requests and forwards them to the appropriate backend service

**Step 3: Nginx Determines Request Type**
- Nginx looks at the request and asks: "Is this for a static file or a PHP file?"
- If it's a static file (images, CSS, JavaScript), Nginx serves it directly
- If it's a PHP file, Nginx needs to forward it to the PHP-FPM container (WordPress)


**Step 4: Nginx Forwards PHP Requests to WordPress via FastCGI**
- Nginx cannot execute PHP code itself—that's why WordPress runs in a separate container with PHP-FPM
- Nginx uses FastCGI protocol to communicate with the WordPress container on wordpress:9000
- The WordPress container processes the PHP code

**Step 5: WordPress Communicates with MariaDB**
- WordPress needs to fetch or store data (user information, posts, pages, etc.)
- WordPress sends a database query to the MariaDB container
- MariaDB processes the query and returns the data back to WordPress

**Step 6: Response Travels Back**
- WordPress generates the HTML page using the data from MariaDB
- WordPress sends the generated page back to Nginx via FastCGI
- Nginx sends the final HTML response back to the visitor's browser
- The visitor sees the website

<div align="center">
  <img src="image/journey of a visitor's request .png" alt="Docker Container Analogy" width="600">
  <br>
</div>

#### What is FastCGI?

**FastCGI (Fast Common Gateway Interface)** is a protocol that allows web servers to communicate with applications that process dynamic content. In your case, Nginx uses FastCGI to send PHP requests to the WordPress container.

**Why Separate Nginx and PHP?**
You might ask: "Why not have Nginx execute PHP directly?" The answer is architecture and performance:

**Nginx cannot execute PHP** - It's a web server designed to serve files, not run application code

**PHP-FPM handles execution** - PHP-FPM (FastCGI Process Manager) is a specialized service designed to run PHP code

**Separation of concerns** - Each service has one job: Nginx handles HTTP requests, PHP-FPM executes PHP code

**Performance** - FastCGI allows Nginx to handle requests while PHP-FPM processes code in parallel

**Scalability** - You could run multiple PHP-FPM containers behind Nginx for load balancing

#### Nginx Dockerfile

**1. Base System - Alpine Linux**

Before we break down your Dockerfile, you need to understand what Alpine Linux is—the foundation of your container.

**Definition: Alpine Linux**

Alpine Linux is a lightweight, minimal Linux operating system designed specifically for containerized environments. It's a complete Linux distribution that includes everything needed to run applications, but stripped down to the essentials.

Think of it this way: if Ubuntu is like a full car with every luxury feature, Alpine is like a motorcycle—it has everything you need to go somewhere, but nothing extra slowing you down.

**Why Alpine for Docker?**
Smaller = Better for Containers

- Storage: Docker images are smaller, faster to download and push

- Performance: Container starts faster because there's less to load

- Security: Fewer components = fewer potential vulnerabilities

- Resource Efficiency: Uses less CPU and memory

- Cost: If hosting containers in the cloud, smaller images = lower costs

---

**What Does ```FROM alpine:3.19``` Mean?**

```bash
FROM alpine:3.19
```
This line tells Docker:

- Start with Alpine Linux version 3.19 as your base
- Download the official Alpine image from Docker Hub
- Use this as the foundation for your Nginx container
- All subsequent commands run inside this Alpine system

The 3.19 is the **version number—Alpine** releases regular updates. By specifying 3.19, you ensure consistency (your container behaves the same way every time you rebuild it).

**2. Core Components - Nginx, OpenSSL**
```bash
RUN apk update && apk add --no-cache \
    nginx \
    openssl \
```

 - ``apk update Updates``: the package index
 - ``--no-cache``: Doesn't store the package cache, reducing image size
 - Packages installed:
     - ``nginx:`` The core web server
     - ``openssl:`` Required for HTTPS configuration

**3. SSL Certificate Generation**

**What is SSL/TLS?**

**SSL (Secure Sockets Layer)** and its successor **TLS (Transport Layer Security)** are protocols that encrypt data traveling between the visitor's browser and your Nginx server. When you visit a website with HTTPS (HTTP Secure), an SSL/TLS certificate protects the data from being intercepted.

**Self-Signed Certificates: Why we use them?**
A self-signed certificate is an SSL certificate that you generate and sign yourself, rather than obtaining one from a trusted Certificate Authority (CA) like Let's Encrypt or Verisign.

- No External Dependency: You don't need to buy or request certificates from external services
- Development/Testing: Self-signed certificates are perfect for local testing and learning environments
- Cost: Completely free
- Speed: Generate them instantly in your Dockerfile
- Simplicity: Ideal for a school project where security validation isn't the main goal

**The Trade-off:** Browsers will show a warning that the certificate is not trusted because it's self-signed. This is normal for development and testing—users can proceed anyway.

<div align="center">
  <img src="image/Self-Signed Certificates.png" alt="Docker Container Analogy" width="600">
  <br>
</div>

```bash
# SSL Certificate setup
RUN mkdir -p /etc/nginx/ssl && \
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout /etc/nginx/ssl/hhadhadi.key \
    -out /etc/nginx/ssl/hhadhadi.crt \
    -subj "/C=MO/L=BG/O=1337/OU=student/CN=hhadhadi.42.fr"
```

- Creates SSL directory
- Generates self-signed certificate:
    - x509: Self-signed cert format
    - nodes: No password protection for private key
    - days 365: Valid for one year
    - newkey rsa:2048: New 2048-bit RSA key for encryption
    - keyout /etc/mginx/ssl/hhadhadi.key: Private key location
    - out: Certificate location (public certificate)
    - subj: sets the certificate subject information, which identifies who the SSL certificat is for

**4. NGINX Configuration**
```bash
# Configuration file copy
COPY conf/nginx.conf /etc/nginx/nginx.conf
```
- Copies custom NGINX configuration

- Defines:
    - Server behavior
    - SSL settings
    - WordPress integration
    - Security parameters

**5. Directory Setup and Permissions**
```bash
RUN mkdir -p /var/www/html && \
    chmod +x /etc/nginx/nginx.conf && \
    mkdir -p /etc/nginx/ssl
```

- `mkdir -p /var/www/html` - Creates the directory where website files will be stored (the `-p` flag creates parent directories if needed)
- `chmod +x /etc/nginx/nginx.conf` - Makes the Nginx configuration file executable
- `mkdir -p /etc/nginx/ssl` - Creates the directory where SSL certificates will be stored


**6. Port Configuration**
```bash
# Expose ports
EXPOSE 443
```
- HTTPS standard port

- Project requirement: only port 443 allowed

- TLS requirement:
   - Must use TLSv1.2 or TLSv1.3
   - Older versions prohibited for security


**7. Container Runtime**
```bash
#Start Nginx
CMD ["nginx", "-g", "daemon off;"]
```
- Starts Nginx in the foreground
- ``-g "daemon off;"``: Keeps Nginx in the foreground for Docker
- Required for Docker to manage the process

---

#### Nginx Configuration

**1 - Core Configuration Sections**
```bash
user nginx;
worker_processes auto;
```
- ``user nginx`` - Nginx runs as the nginx user for security
- ``worker_processes auto`` - Automatically uses optimal number of CPU cores

**2 -The Server Block: Listening for Connections**
```bash
server {
 listen 443 ssl;
 listen [::]:443 ssl;
 server_name hhadhadi.42.fr localhost;
```
- ``listen 443 ssl`` - Listen on port 443 with SSL enabled (IPv4)
- ``listen [::]:443 ssl`` - Listen on port 443 with SSL enabled (IPv6)
- ``server_name`` - Respond to these domain names

**3- SSL Configuration: Encrypting Traffic**
```bash
ssl_protocols TLSv1.2 TLSv1.3;
 ssl_certificate /etc/nginx/ssl/hhadhadi.crt;
 ssl_certificate_key /etc/nginx/ssl/hhadhadi.key;
```

- ``ssl_protocols TLSv1.2 TLSv1.3`` - Use modern, secure encryption standards
- ``ssl_certificate`` - Path to the SSL certificate file
- ``ssl_certificate_key`` - Path to the private key file

**4- Serving WordPress**
```bash
root /var/www/html;
 index index.php;
```
- ``root /var/www/html`` - Base directory for serving files (shared volume)
- ``index index.php`` - Default file to serve when requesting a directory

**5- Static File Handling**
```bash
location / {
 try_files $uri $uri/ /index.php?$args;
 }
 ```
- ``location / ``- Applies to all requests
- ``try_files $uri $uri/ /index.php?$args`` - Try to serve the requested file, then directory, then send to WordPress
This allows WordPress to handle URLs that don't correspond to actual files

**6- PHP Request Routing via FastCGI**
```bash
location ~ \.php$ {
 fastcgi_pass wordpress:9000;
 include fastcgi_params;
 fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
 }
 ```
This is the critical FastCGI configuration:

- ``location ~ \.php$ `` - Match any request ending in .php (regular expression)
- `` fastcgi_pass wordpress:9000 `` - Send this request to the WordPress container on port 9000
    - wordpress = hostname of the PHP-FPM container
    - 9000 = port where PHP-FPM listens
- ``include fastcgi_params`` - Include standard FastCGI parameters (HTTP headers, query strings, etc.)
- ``fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name`` - Tell PHP-FPM the full path to the script file

---
### Wordpress

#### What is Wordpress
WordPress is a **content management system (CMS)** and application framework that generates dynamic web content. Unlike static HTML files, WordPress stores content in a database (MariaDB) and generates web pages on-demand.

In the project, WordPress runs in a container with PHP-FPM (FastCGI Process Manager). This means:

- **WordPress container** = Runs the PHP application code
- **PHP-FPM** = Executes PHP code when Nginx forwards requests via FastCGI
- **MariaDB** = Stores all WordPress data (posts, users, settings, etc.)

When Nginx receives a request for a PHP file, it sends it to WordPress via FastCGI on port 9000. WordPress executes the code, queries the database if needed, and returns HTML to Nginx.


#### Wordpress Dockerfile
**1- Base System**
```bash
FROM alpine:3.19
```

**2- Installing PHP and Dependencies**
```bash
RUN apk update && apk add \
    curl \
    php82 \
    php82-fpm \
    php82-mysqli \
    php82-phar \
    php82-mbstring \
    php82-json \
    php82-curl \
    php82-dom \
    php82-exif \
    php82-fileinfo \
    php82-openssl \
    php82-xml \
    php82-zip \
    mariadb-client \
    php82-tokenizer \
    php82-simplexml
```
- **PHP Extensions Explained:**
   - Core PHP Packages:

       - ``php82 ``- PHP 8.2 core runtime
       - `` php82-fpm ``- FastCGI Process Manager (listens on port 9000 for Nginx requests)

   - WordPress Required Extensions:

      - ``php82-mysqli`` - Database connection to MariaDB
      - ``php82-curl`` - HTTP requests (WordPress plugins/updates)
      - ``php82-json ``- JSON data processing
      - `` php82-xml`` - XML parsing for feeds and exports
      - ``php82-zip ``- Archive handling for plugin/theme updates
      - ``php82-openssl`` - SSL/TLS encryption support

   - WordPress Recommended Extensions:

      - ``php82-mbstring`` - Multi-byte string handling (international characters)
      - ``php82-dom ``- DOM document manipulation
      -`` php82-exif ``- Image metadata reading
      - ``php82-fileinfo ``- File type detection
      - ``php82-tokenizer`` - Code token processing
      - ``php82-simplexml`` - Simple XML parsing

   - System Utilities:

      - ``curl`` - Download files from the internet (used to install WordPress)
      - ``mariadb-client ``- Command-line tools to connect to MariaDB (debugging)

**3- Installing WordPress CLI (Command-Line Tool)**
```bash
RUN curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar && \
    chmod +x wp-cli.phar && \
    mv wp-cli.phar /usr/local/bin/wp
```

- ``curl -O`` - Downloads the WordPress CLI tool from GitHub
- ``chmod +x wp-cli.phar`` - Makes it executable
- ``mv wp-cli.phar /usr/local/bin/wp`` - Moves it to system PATH so you can run wp command anywhere

**Why WordPress CLI?**
WordPress CLI (wp) is a command-line tool that automates WordPress setup:

- Download WordPress core files
- Generate wp-config.php configuration file
- Install WordPress database tables
- Create admin user
- Install plugins
- All without using the web browser installer

This is perfect for Docker automation—the entrypoint script uses wp commands to set up WordPress automatically.

**4- Directory and Entrypoint Setup**
```bash
RUN mkdir -p /var/www/html
COPY tools/wordpress-entrypoint.sh /
RUN chmod +x /wordpress-entrypoint.sh
EXPOSE 9000
CMD ["/wordpress-entrypoint.sh"]
```

- ``mkdir -p /var/www/html`` - Creates the directory where WordPress files will live (shared with Nginx via volume mount)
- ``COPY tools/wordpress-entrypoint.sh /`` - Copies the startup script into the container
- ``chmod +x /wordpress-entrypoint.sh`` - Makes the script executable
- ``EXPOSE 9000 ``- Documents that PHP-FPM listens on port 9000
- ``CMD ["/wordpress-entrypoint.sh"]`` - Runs the entrypoint script when container starts

#### Wordpress Configuration

**1-Configure PHP-FPM to Listen on Port 9000**

``` bash
#!/bin/sh
cd /var/www/html
set -e
if [ ! -e /etc/.firstrun ]; then
sed -i 's/listen = 127.0.0.1:9000/listen = 9000/g' /etc/php82/php-fpm.d/www.conf
touch /etc/.firstrun
fi
```

- ``cd /var/www/html``: Navigate to WordPress directory
- ``set -e``: Exit script if any command fails (error handling)
- ``if [ ! -e /etc/.firstrun ]``: Check if this is the first run (run only once)
- ``sed -i 's/listen = 127.0.0.1:9000/listen = 9000/g' ``: Change PHP-FPM configuration
    - Default: listen = 127.0.0.1:9000 (localhost only, no network access)
    - Changed to: listen = 9000 (all interfaces, Nginx can connect via network)
- ``touch /etc/.firstrun``: Create a marker file so this only runs once

**Why this change?**
By default, PHP-FPM listens only on localhost. In Docker, Nginx is in a separate container, so it needs to connect via the network. Changing to ``listen = 9000`` allows Nginx to reach PHP-FPM on ``rdpress:9000``.

**2- Wait for MariaDB**
``` bash
echo "Starting PHP-FPM..."
sleep 10
```

- Waits 10 seconds for MariaDB to be ready
- Prevents WordPress installation from failing if database isn't ready yet

**3-Download Wordpress core concept**
```bash
 wp core download --allow-root
 ```

- Downloads WordPress source code (~70MB of files)
- ``--allow-root`` - Allow running as root user (required in containers)
- Creates all WordPress files in ``/var/www/html``.

**4- Generate wp-config.php**
``` bash
    wp config create \
        --dbname=$WORDPRESS_DB_NAME \
        --dbuser=$WORDPRESS_DB_USER \
        --dbpass=$WORDPRESS_DB_PASSWORD \
        --dbhost=$WORDPRESS_DB_HOST \
        --allow-root
```

- Creates the configuration file that connects WordPress to MariaDB
- Uses environment variables (passed from docker-compose.yml) for database credentials:

   - ``$WORDPRESS_DB_NAME`` - Database name
   - ``$WORDPRESS_DB_USER`` - Database user
   - ``$WORDPRESS_DB_PASSWORD`` - Database password
   -``$WORDPRESS_DB_HOST`` - Database hostname (e.g., mariadb)

**5- Install WordPress Database Tables**
``` bash
 wp core install \
        --url=$WORDPRESS_URL \
        --title=$WORDPRESS_TITLE \
        --admin_user=$WORDPRESS_ADMIN_USER \
        --admin_password=$WORDPRESS_ADMIN_PASSWORD \
        --admin_email=$WORDPRESS_ADMIN_EMAIL \
        --allow-root
```
- Creates database tables for posts, users, settings, etc.
- Sets up the admin user
- Parameters from environment variables:
    - ``$WORDPRESS_URL`` - Your website URL
    - ``$WORDPRESS_TITLE ``- Website title
    - ``$WORDPRESS_ADMIN_USER`` - Admin username
    - ``$WORDPRESS_ADMIN_PASSWORD`` - Admin password
    - ``$WORDPRESS_ADMIN_EMAIL`` - Admin email

**6- Create a Second WordPress User**
```bash
if [ -n "$WORDPRESS_USER2_LOGIN" ] && [ -n "$WORDPRESS_USER2_EMAIL" ] && [ -n "$WORDPRESS_USER2_PASSWORD" ]; then
echo "Creating second WordPress user..."
wp user create \
"$WORDPRESS_USER2_LOGIN" \
"$WORDPRESS_USER2_EMAIL" \
--role="${WORDPRESS_USER2_ROLE:-author}" \
--user_pass="$WORDPRESS_USER2_PASSWORD" \
--allow-root
fi
```
- Checks if environment variables for a second user are set
- If yes, creates a second WordPress user account
- `--role="${WORDPRESS_USER2_ROLE:-author}"` - Use specified role, default to "author" if not set

---
### Mariadb

#### What is Mariadb
MariaDB is a **relational database management system** (RDBMS) and a drop-in replacement for MySQL. It stores all WordPress data in organized tables: posts, pages, users, comments, settings, and more.
MariaDB is the data persistence layer:

WordPress queries MariaDB to fetch and store content
    - MariaDB listens on port 3306 (default MySQL port)
    - Data is stored in /var/lib/mysql inside the container
    - WordPress connects using the hostname mariadb via the Docker network

#### Mariadb Dockerfile
**1-Base System - Alpine Linux**
```bash
From alpine:3.19
```

**2- Installing MariaDB**
```bash
RUN apk update && apk add --no-cache mariadb mariadb-client
```
- ``mariadb``: The core database server
- ``mariadb-client``: Command-line tools to interact with MariaDB

**3- Configuration File Setup**
```bash
COPY conf/mariadb-server.cnf /etc/my.cnf.d/mariadb-server.cnf
```
- This copies your custom MariaDB configuration file into the container
- The file contains important settings like:
    - Network configuration
    - Character set settings
    - Buffer sizes
    - Performance parameters
- Without this, MariaDB would use default settings which might not be optimal
- mariadb-server.cnf is the MariaDB configuration file
  ```bash
          [mysqld]
          datadir = /var/lib/mysql
          socket = /run/mysqld/mysqld.socket
          bind_address=*
          port = 3306
          user = mysql
   ```
     - Basic server configuration:
          - Runs as mysql user
          - PID file location for process management
          - Unix socket location for local connections
          - Standard port 3306
          - Data directory location
          - Error log location
          - Allows connections from any IP address

**3- Entrypoint Script Setup**

```bash
COPY tools/mariadb.sh /
RUN chmod +x /mariadb.sh
EXPOSE 3306
CMD ["/mariadb.sh"]
```

- ``COPY tools/mariadb.sh /`` - Copies the initialization script into the container
- ``chmod +x /mariadb.sh`` - Makes the script executable
- ``EXPOSE 3306`` - Documents that MariaDB listens on port 3306
- ``CMD ["/mariadb.sh"] `` - Runs the entrypoint script when the container starts


#### Mariadb Script

**1-Check if Database is Already Initialized**
```bash
if [ ! -d "/var/lib/mysql/mysql" ]; then
```

- Checks if the mysql system database directory exists
- If it doesn't exist, this is the first run and we need to initialize MariaDB
- If it exists, MariaDB is already set up (skip initialization)

**2- Initialize MariaDB Data Directory**
```bash
echo "Initializing MariaDB data directory..."
mysql_install_db --user=mysql --datadir=/var/lib/mysql
```

What ``mysql_install_db`` does:
 - Creates the MariaDB system databases (mysql, performance_schema, etc.)
 - Sets up default tables and privilege
 - Prepares ``/var/lib/mysql`` for use
 - ``--user=mysql`` - Run as the mysql user (security)
 - ``--datadir=/var/lib/mysql`` - Specify where to create database files

**3- Bootstrap Configuration**
```bash
mysqld --user=mysql --bootstrap << EOF
```
- ``mysqld --bootstrap`` - Starts MariaDB in a special mode that reads SQL commands from stdin
- Allows running SQL commands before the server fully starts
- Used for initial configuration and security hardening

**4- Secure the Root User**
```bash
FLUSH PRIVILEGES;
ALTER USER 'root'@'localhost' IDENTIFIED BY '$SQL_ROOT_PASSWORD';
```

- ``FLUSH PRIVILEGES`` - Reload the privilege tables to apply changes
- ALTER USER ``'root'@'localhost'`` - Changes the root user's password
- IDENTIFIED BY ``'$SQL_ROOT_PASSWORD'`` - Sets root password from environment variable
- Security: Default MariaDB has no root password; this fixes that

**5- Create WordPress Database**
```bash
CREATE DATABASE IF NOT EXISTS $SQL_DATABASE;
```

- Creates the database where WordPress will store its data
- IF NOT EXISTS - Prevents errors if the database already exists
- ``$SQL_DATABASE`` - Database name from environment variable (e.g., wordpress_db)

**6- Create WordPress User**
```bash
CREATE USER '$SQL_USER'@'%' IDENTIFIED BY '$SQL_PASSWORD';
```
- Creates a new database user for WordPress
- ``'$SQL_USER'@'%'`` - Username with access from any host (% = wildcard)
- IDENTIFIED BY ``'$SQL_PASSWORD'`` - Sets the user's password
- WordPress will use these credentials to connect

**7- Remove Anonymous Users**
```bash
DELETE FROM mysql.user WHERE User='';
```
- Deletes users with empty usernames (anonymous users)
- Security: Anonymous users are a security risk
- Default MariaDB installations have anonymous users

**8- Apply All Changes**
```bash
FLUSH PRIVILEGES;
EOF
fi
```
- ``FLUSH PRIVILEGES`` - Reload privilege tables to apply all security changes
- ``EOF`` - Ends the SQL input to mysqld --bootstrap
- ``fi`` - Closes the if statement (initialization only runs once)

**9- Start MariaDB Server**
```bash
echo "Starting MariaDB server..."
exec mysqld_safe
```

- ``mysqld_safe`` - A wrapper script that starts mysqld with extra safety features
- Monitors the MariaDB process and restarts it if it crashes
- ``exec`` - Replaces the shell process with mysqld_safe (makes it the main process)
