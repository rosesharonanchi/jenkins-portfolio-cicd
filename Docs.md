
# Technical Documentation
# Jenkins Portfolio CI/CD Pipeline

## 1. Introduction

### 1.1 Purpose

This document describes the design, configuration, implementation, and execution of a Continuous Integration and Continuous Deployment (CI/CD) pipeline for an existing portfolio website.

The pipeline uses Jenkins to automate source code retrieval, application testing, Docker image creation, image validation, image publishing, and build notifications.

The objective is to demonstrate how commonly used DevOps tools can be integrated into a practical software delivery workflow.

### 1.2 Project Objectives

The main objectives are to:

- Integrate a GitHub repository with Jenkins.
- Automate basic portfolio validation.
- Containerize the portfolio using Docker.
- Validate the generated Docker image.
- Publish Docker images to Docker Hub.
- Configure Slack notifications for pipeline results.
- Deploy and access the containerized website locally.

### 1.3 Scope

The project covers the CI/CD automation of a static portfolio website served by Nginx.

It includes the Jenkins pipeline, Docker configuration, source code management, image publishing, and notification integration.

---

## 2. Technology Stack

| Technology | Role |
|---|---|
| HTML | Defines the website structure. |
| CSS | Provides website styling. |
| JavaScript | Implements frontend functionality. |
| Git | Tracks source code changes. |
| GitHub | Hosts the source code repository. |
| Jenkins | Orchestrates the CI/CD pipeline. |
| Docker | Builds and runs application containers. |
| Nginx | Serves the static portfolio website. |
| Docker Hub | Stores and distributes Docker images. |
| Slack | Receives pipeline status notifications. |
| Git Bash | Provides a command-line environment on Windows. |

---

## 3. System Architecture

### 3.1 Architecture Overview

The system uses GitHub as the source code repository and Jenkins as the automation server.

Docker is used to package the portfolio into an image. The generated image is published to Docker Hub, while Slack provides notifications about pipeline execution.

### 3.2 Workflow

```text
Developer
    |
    v
GitHub Repository
    |
    v
Jenkins Pipeline
    |
    v
Source Code Checkout
    |
    v
Portfolio Validation
    |
    v
Docker Image Build
    |
    v
Docker Image Validation
    |
    v
Docker Hub Publishing
    |
    v
Slack Notification
    |
    v
Container Deployment
```

### 3.3 Component Responsibilities

| Component | Responsibility |
|---|---|
| GitHub | Source code storage and version control integration. |
| Jenkins | Pipeline execution and stage orchestration. |
| Jenkins Agent | Executes pipeline steps. |
| Docker Daemon | Builds, tests, and pushes Docker images. |
| Docker Hub | Stores published images. |
| Slack | Receives build status notifications. |

### 3.4 Jenkins and Docker Architecture

Jenkins runs inside a Docker container.

A separate Docker-in-Docker (DinD) container provides the Docker daemon used by Jenkins.

The containers communicate over a Docker network named `jenkins`.

The Jenkins container connects to the Docker daemon through:

```text
DOCKER_HOST=tcp://docker:2376
```

TLS certificates are shared through a Docker volume to secure the Docker client-to-daemon connection.

This architecture allows Jenkins to execute Docker commands without running a separate Docker daemon inside the Jenkins container.

---

## 4. Repository Structure

The project uses the following directory structure:

```text
jenkins-app/
│
├── css/
├── img/
├── js/
│
├── .dockerignore
├── Dockerfile
├── Dockerfile.jenkins
├── Docs.md
├── ReadMe.md
├── index.html
├── Jenkinsfile
└── test.sh
```

### 4.1 File Descriptions

| File or Directory | Description |
|---|---|
| `index.html` | Main entry point of the portfolio website. |
| `css/` | Contains website stylesheets. |
| `js/` | Contains JavaScript files. |
| `img/` | Stores portfolio images and visual assets. |
| `.dockerignore` | Excludes selected files from the Docker build context. |
| `Dockerfile` | Defines the portfolio Docker image. |
| `Dockerfile.jenkins` | Defines the custom Jenkins image. |
| `Jenkinsfile` | Defines the Jenkins pipeline. |
| `test.sh` | Contains automated portfolio validation checks. |
| `ReadMe.md` | Provides the project overview. |
| `Docs.md` | Contains technical project documentation. |

---

## 5. Docker Configuration

### 5.1 Portfolio Dockerfile

The portfolio is packaged using Nginx.

The Dockerfile is:

```dockerfile
FROM nginx:alpine

COPY . /usr/share/nginx/html/

EXPOSE 80
```

### 5.2 Instruction Description

**FROM nginx:alpine**

Uses the lightweight Alpine-based Nginx image as the base image.

**COPY . /usr/share/nginx/html/**

Copies the project files into the directory served by Nginx.

**EXPOSE 80**

Documents the port used by the Nginx web server.

### 5.3 Image Naming

The Docker image is named:

```text
rosesharon/jenkins-portfolio-cicd
```

Jenkins builds two image tags:

```text
rosesharon/jenkins-portfolio-cicd:<BUILD_NUMBER>
rosesharon/jenkins-portfolio-cicd:latest
```

The build number identifies a specific pipeline image version. The `latest` tag identifies the most recently published image.

---

## 6. Automated Portfolio Testing

### 6.1 Test Script

The project uses a shell script named `test.sh`.

The script validates the basic structure of the portfolio before the Docker image is built.

### 6.2 Validation Checks

The script verifies:

1. The `index.html` file exists.
2. The `css` directory exists.
3. The `js` directory exists.
4. The `img` directory exists.
5. The HTML document contains an HTML element.
6. The document contains a title element.
7. The document contains a body element.

### 6.3 Execution

Jenkins executes the script using:

```bash
sh test.sh
```

### 6.4 Expected Result

If all checks pass, the script displays:

```text
ALL PORTFOLIO TESTS PASSED!
```

If a required file or directory is missing, the script returns a non-zero exit status.

This causes Jenkins to mark the test stage as failed and stop the normal pipeline execution.

### 6.5 Purpose

Automated testing helps detect basic project structure problems before image creation.

These checks are structural tests; they do not replace browser-based, functional, or visual website testing.

---

## 7. Jenkins Configuration

### 7.1 Jenkins Environment

Jenkins runs locally inside Docker.

The Jenkins dashboard is available at:

```text
http://localhost:8080
```

The Jenkins pipeline job is named:

```text
jenkins-portfolio-cicd
```

### 7.2 Pipeline Job Configuration

The job is configured using **Pipeline script from SCM**.

Configuration:

| Setting | Value |
|---|---|
| Definition | Pipeline script from SCM |
| SCM | Git |
| Repository URL | `https://github.com/rosesharonanchi/jenkins-portfolio-cicd.git` |
| Credentials | `github-credentials` |
| Branch | `*/main` |
| Script Path | `Jenkinsfile` |

### 7.3 Configuration Explanation

**Pipeline script from SCM**

Instructs Jenkins to retrieve the pipeline definition from a source code repository.

**Git**

Specifies Git as the source control system.

**Repository URL**

Identifies the GitHub repository containing the portfolio.

**Credentials**

Allows Jenkins to authenticate when accessing the repository.

**Branch**

Specifies the branch Jenkins should retrieve.

**Script Path**

Identifies the location of the Jenkinsfile.

Using Pipeline from SCM allows pipeline changes to be version-controlled alongside the application source code.

---

## 8. Jenkins Credentials Management

Jenkins uses stored credentials to authenticate with external services.

The following credential IDs are configured:

| Credential ID | Credential Type | Purpose |
|---|---|---|
| `github-credentials` | Username with password | GitHub repository authentication. |
| `dockerhub-credentials` | Username with password | Docker Hub authentication and image publishing. |
| `slack-webhook` | Secret text | Slack Incoming Webhook authentication. |

### 8.1 GitHub Credential

The GitHub credential contains the repository access information required by Jenkins.

A personal access token is used for authentication.

The token should have only the permissions required for the repository operation.

### 8.2 Docker Hub Credential

The Docker Hub credential contains the Docker Hub username and access token.

The token is used by Jenkins to authenticate before pushing images.

### 8.3 Slack Credential

The Slack credential stores the Incoming Webhook URL as secret text.

The Jenkinsfile accesses this credential during notification execution.

### 8.4 Security Considerations

- Never store access tokens in the Jenkinsfile.
- Never commit webhook URLs or passwords to GitHub.
- Use Jenkins Credentials for sensitive values.
- Use tokens with the minimum required permissions.
- Rotate credentials if they are accidentally exposed.

---

## 9. Jenkins Pipeline Implementation

### 9.1 Pipeline Environment

The Jenkinsfile defines the Docker image name using an environment variable:

```groovy
environment {
    IMAGE_NAME = 'rosesharon/jenkins-portfolio-cicd'
}
```

Jenkins also provides built-in variables such as:

- `BUILD_NUMBER`: Current pipeline build number.
- `BUILD_URL`: URL of the current build.
- `JOB_NAME`: Name of the Jenkins job.

These variables are used during image tagging and notifications.

### 9.2 Stage 1 – Checkout

```groovy
stage('Checkout') {
    steps {
        echo 'Checking out portfolio from GitHub'
        checkout scm
    }
}
```

**Function:**

Retrieves the source code from the configured GitHub repository.

**Purpose:**

Makes the latest source files available in the Jenkins workspace for subsequent stages.

### 9.3 Stage 2 – Test Portfolio

```groovy
stage('Test Portfolio') {
    steps {
        echo 'Testing portfolio structure'
        sh 'sh test.sh'
    }
}
```

**Function:**

Executes the portfolio test script.

**Purpose:**

Validates the required files and basic HTML structure before Docker image creation.

### 9.4 Stage 3 – Build Docker Image

```groovy
stage('Build Docker Image') {
    steps {
        echo 'Building portfolio Docker image'

        sh '''
            docker build \
            -t "$IMAGE_NAME:$BUILD_NUMBER" \
            -t "$IMAGE_NAME:latest" .
        '''
    }
}
```

**Function:**

Builds the Docker image using the portfolio Dockerfile.

**Purpose:**

Packages the website and its required assets into a container image.

Two tags are assigned to the image:

- A unique build-number tag.
- A `latest` tag.

### 9.5 Stage 4 – Test Docker Image

```groovy
stage('Test Docker Image') {
    steps {
        echo 'Testing Nginx configuration'

        sh '''
            docker run --rm \
            --entrypoint nginx \
            "$IMAGE_NAME:$BUILD_NUMBER" -t
        '''
    }
}
```

**Function:**

Runs the Nginx configuration test inside a temporary container.

**Purpose:**

Checks that the Nginx configuration is valid before publishing the image.

The `--rm` option automatically removes the temporary container after execution.

### 9.6 Stage 5 – Push to Docker Hub

```groovy
stage('Push to Docker Hub') {
    steps {
        withCredentials([
            usernamePassword(
                credentialsId: 'dockerhub-credentials',
                usernameVariable: 'DOCKERHUB_USER',
                passwordVariable: 'DOCKERHUB_TOKEN'
            )
        ]) {
            sh '''
                echo "$DOCKERHUB_TOKEN" |
                docker login -u "$DOCKERHUB_USER" --password-stdin

                docker push "$IMAGE_NAME:$BUILD_NUMBER"
                docker push "$IMAGE_NAME:latest"

                docker logout
            '''
        }
    }
}
```

**Function:**

Authenticates with Docker Hub and publishes both image tags.

**Execution sequence:**

1. Jenkins retrieves the Docker Hub credentials.
2. Docker authenticates using the username and token.
3. The build-number image is pushed.
4. The latest image is pushed.
5. Docker logs out.

**Purpose:**

Makes the generated application image available through the Docker Hub repository.

---

## 10. Slack Notification Integration

### 10.1 Purpose

Slack integration provides notifications about the result of the Jenkins pipeline.

This allows developers to receive build feedback without continuously monitoring the Jenkins dashboard.

### 10.2 Configuration

A Slack Incoming Webhook is created and stored in Jenkins Credentials.

Credential ID:

```text
slack-webhook
```

Credential type:

```text
Secret text
```

The Jenkinsfile retrieves the webhook using:

```groovy
withCredentials([
    string(
        credentialsId: 'slack-webhook',
        variable: 'SLACK_WEBHOOK'
    )
]) {
    // Notification command
}
```

### 10.3 Success Notification

The success notification is executed from the pipeline's `post` section when the pipeline succeeds.

It reports:

- Job name.
- Build number.
- Build URL.
- Successful execution status.

### 10.4 Failure Notification

The failure notification is executed when the pipeline fails.

It provides the job name, build number, and build URL to help identify the failed execution.

### 10.5 Notification Reliability

Notification delivery should not unintentionally change the result of an otherwise successful pipeline.

The notification shell command can handle delivery errors separately so that a temporary Slack connectivity problem does not turn a successful image build and push into a failed build.

---

## 11. Docker Hub Image Repository

### 11.1 Repository

The project image is published to:

https://hub.docker.com/r/rosesharon/jenkins-portfolio-cicd

Image name:

```text
rosesharon/jenkins-portfolio-cicd
```

### 11.2 Image Tags

The pipeline publishes:

```text
rosesharon/jenkins-portfolio-cicd:<BUILD_NUMBER>
rosesharon/jenkins-portfolio-cicd:latest
```

### 11.3 Purpose of Versioned Images

The build-number tag allows a particular pipeline image to be identified and retrieved.

The `latest` tag provides a convenient reference to the most recently pushed image.

---

## 12. Application Deployment

### 12.1 Pull the Image

To retrieve the published image:

```bash
docker pull rosesharon/jenkins-portfolio-cicd:latest
```

### 12.2 Run the Container

```bash
docker run -d \
  --name jenkins-portfolio-cicd \
  -p 8081:80 \
  rosesharon/jenkins-portfolio-cicd:latest
```

### 12.3 Command Explanation

| Option | Description |
|---|---|
| `docker run` | Creates and starts a container. |
| `-d` | Runs the container in detached mode. |
| `--name` | Assigns a container name. |
| `-p 8081:80` | Maps host port 8081 to container port 80. |

### 12.4 Access the Website

Open:

```text
http://localhost:8081
```

The Nginx server inside the container serves the portfolio website.

### 12.5 Container Management

Check running containers:

```bash
docker ps
```

Stop the portfolio container:

```bash
docker stop jenkins-portfolio-cicd
```

Remove the portfolio container:

```bash
docker rm jenkins-portfolio-cicd
```

View local Docker images:

```bash
docker images
```

---

## 13. Pipeline Execution Procedure

The following procedure describes how to execute the CI/CD pipeline.

1. Start Docker Desktop.
2. Ensure the Jenkins and Docker daemon containers are running.
3. Access Jenkins at `http://localhost:8080`.
4. Open the `jenkins-portfolio-cicd` job.
5. Select **Build Now**.
6. Open the generated build number.
7. Select **Console Output**.
8. Review the output of each pipeline stage.
9. Confirm that the Docker image was pushed to Docker Hub.
10. Verify that the Slack notification was received.

A successful execution should complete all pipeline stages and execute the success notification.

---

## 14. Troubleshooting

### 14.1 Jenkins Cannot Connect to Docker

**Possible cause:** The Docker daemon container is stopped.

**Solution:**

```bash
docker start jenkins-docker
```

Check the running containers:

```bash
docker ps
```

### 14.2 GitHub Checkout Failure

**Possible causes:**

- Incorrect repository URL.
- Invalid GitHub token.
- Incorrect branch configuration.

**Solution:**

Verify the repository URL, branch, and `github-credentials` entry in Jenkins.

### 14.3 Portfolio Test Failure

**Possible cause:** A required file or directory is missing.

**Solution:**

Verify the existence of:

```text
index.html
css/
js/
img/
```

Run the test script locally:

```bash
sh test.sh
```

### 14.4 Docker Hub Push Failure

**Possible causes:**

- Incorrect Docker Hub credentials.
- Invalid or expired access token.
- Insufficient token permissions.

**Solution:**

Verify the `dockerhub-credentials` entry and ensure the token has the required write permissions.

### 14.5 Slack Notification Failure

**Possible causes:**

- Invalid or revoked webhook.
- Incorrect Jenkins credential configuration.
- Network or DNS connectivity issue.

**Solution:**

Verify that `slack-webhook` contains a valid Slack Incoming Webhook URL.

Check the Jenkins console output for the notification error.

---

## 15. Security Considerations

The pipeline uses Jenkins Credentials to separate sensitive information from source code.

The following practices should be maintained:

- Store access tokens in Jenkins Credentials.
- Do not expose secrets in console output.
- Do not commit sensitive configuration to GitHub.
- Use restricted access tokens.
- Rotate exposed credentials.
- Keep Jenkins and Docker configurations appropriately secured.

The Docker daemon connection in this project uses TLS certificates to protect client-to-daemon communication.

---

## 16. Limitations and Future Improvements

The current project implements basic structural testing and Nginx configuration validation.

Possible future improvements include:

- Adding HTML validation.
- Introducing automated browser testing.
- Adding security scanning for Docker images.
- Configuring automatic pipeline triggers on GitHub changes.
- Adding deployment to a remote server.
- Implementing monitoring and logging.
- Adding environment-specific deployment stages.

These improvements can extend the pipeline beyond basic CI/CD automation.

---

## 17. Conclusion

This project demonstrates the integration of Jenkins, GitHub, Docker, Docker Hub, Nginx, and Slack into a practical CI/CD workflow.

GitHub provides source code management, Jenkins orchestrates automated execution, Docker packages the application, Docker Hub stores the generated image, and Slack communicates pipeline results.

The implementation demonstrates how DevOps tools can reduce manual deployment tasks and provide a repeatable application delivery process.
