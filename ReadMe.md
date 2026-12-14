
# Jenkins Portfolio CI/CD Pipeline

A personal portfolio website integrated with an automated CI/CD pipeline using **Jenkins, GitHub, Docker, Docker Hub, and Slack**.

## Project Overview

This project demonstrates how DevOps tools can automate the testing, containerization, and publishing of an existing portfolio website.

Jenkins manages the pipeline and executes each stage automatically, reducing the need for manual deployment tasks.

## Technologies

| Technology | Purpose |
|---|---|
| HTML, CSS, JavaScript | Portfolio frontend |
| Git | Version control |
| GitHub | Source code repository |
| Jenkins | CI/CD automation |
| Docker | Application containerization |
| Docker Hub | Docker image registry |
| Slack | Build notifications |
| Nginx | Web server |
| Git Bash | Windows command-line environment |

## CI/CD Workflow

The pipeline consists of the following stages:

1. **Checkout:** Retrieves the source code from GitHub.
2. **Test Portfolio:** Executes shell tests to validate the project structure.
3. **Build Docker Image:** Packages the portfolio using the Dockerfile.
4. **Test Docker Image:** Validates the Nginx configuration.
5. **Push to Docker Hub:** Publishes the versioned and latest images.
6. **Slack Notification:** Reports the pipeline result.

## Project Structure

```text
jenkins-app/
├── css/
├── img/
├── js/
├── .dockerignore
├── Dockerfile
├── Dockerfile.jenkins
├── Docs.md
├── ReadMe.md
├── index.html
├── Jenkinsfile
└── test.sh
```

## Repository Links

- **GitHub:** https://github.com/rosesharonanchi/jenkins-portfolio-cicd
- **Docker Hub:** https://hub.docker.com/r/rosesharon/jenkins-portfolio-cicd

## Run the Docker Image

Pull the image:

```bash
docker pull rosesharon/jenkins-portfolio-cicd:latest
```

Run the container:

```bash
docker run -d \
  --name jenkins-portfolio-cicd \
  -p 8081:80 \
  rosesharon/jenkins-portfolio-cicd:latest
```

Access the portfolio:

http://localhost:8081

## Jenkins

Jenkins dashboard: http://localhost:8080

Pipeline job: `jenkins-portfolio-cicd`

## Learning Objectives

This project demonstrates practical experience with:

- Jenkins pipeline creation and configuration.
- GitHub source code integration.
- Automated shell testing.
- Docker image building and validation.
- Docker Hub image publishing.
- Jenkins credential management.
- Slack notification integration.
- Containerized website deployment.

## Documentation

See [Docs.md](Docs.md) for the technical documentation, including architecture, configuration, pipeline implementation, deployment, and troubleshooting.

