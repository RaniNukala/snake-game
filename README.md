# Zero-Jenkins DevOps CI/CD & Kubernetes Deployment: Snake Game

An automated, cloud-native CI/CD pipeline that provisions lightweight AWS infrastructure using **Terraform**, packages an HTML5 Canvas **Snake Game** into an **Nginx Docker container**, and automates builds and rolling Kubernetes deployments via **GitHub Actions** and **Kubernetes (`k3s`)**—with **zero Jenkins server overhead**.

---

## Architecture Overview

```text
Developer (Git Push) ──► GitHub Actions (Cloud CI/CD)
                               │
     ┌─────────────────────────┴─────────────────────────┐
     ▼                                                   ▼
Build & Push Docker Image                   Deploy to Kubernetes (k3s)
(nukalarani/snake-game:latest)            (SCP Manifest + Rolling Update)
     │                                                   │
     └──────────────────► Docker Hub ◄───────────────────┘
                                                         │
                                                         ▼
                                            Live App on NodePort :30082
```

### Tech Stack
* **Cloud & IaC:** AWS EC2 (`Ubuntu 24.04`), Security Groups, Terraform
* **CI/CD Automation:** GitHub Actions (`.github/workflows/deploy.yml`)
* **Containerization & Registry:** Docker (`nginx:alpine`), Docker Hub
* **Orchestration:** Kubernetes (`k3s`), `kubectl`, `Deployment` (2 replicas) & `NodePort` Service (`30082`)
* **Frontend Application:** HTML5 Canvas, CSS3, Vanilla JavaScript

---

## Repository Structure

```text
snake-game/
├── .github/
│   └── workflows/
│       └── deploy.yml     # Automated GitHub Actions CI/CD workflow
├── terraform/
│   ├── provider.tf        # AWS provider configuration
│   └── main.tf            # EC2 instance, Security Group (22, 30082), & k3s bootstrap
├── index.html             # Snake game canvas & score UI
├── style.css              # Dark-mode styling
├── script.js              # Game loop, collision detection, & localStorage high score
├── Dockerfile             # Lightweight Nginx container build
├── k8s.yaml               # Kubernetes Deployment (2 replicas) & NodePort Service (30082)
├── .gitignore             # Excludes Terraform state, providers, and SSH keys
└── README.md              # Project documentation
```

---

## Step 1: Provision Infrastructure with Terraform

Terraform creates a Free-Plan eligible EC2 instance (`t3.small`), opens ports **`22`** (SSH) and **`30082`** (NodePort), and installs lightweight Kubernetes (**`k3s`**).

```bash
cd terraform
terraform init
terraform apply -auto-approve
```

Copy the **`ec2_public_ip`** printed by Terraform.

---

## Step 2: Configure GitHub Actions Secrets

Navigate to **GitHub Repository → Settings → Secrets and variables → Actions** and add the following **4 repository secrets**:

| Secret Name | Description |
| :--- | :--- |
| `DOCKER_USERNAME` | Docker Hub username (`nukalarani`) |
| `DOCKER_PASSWORD` | Docker Hub Personal Access Token |
| `EC2_HOST` | Public IP address of the EC2 instance |
| `EC2_SSH_KEY` | Private SSH key (`.pem`) used to connect to EC2 |

---

## Step 3: Automated Deployment via GitHub Actions

Every push to the `main` branch automatically triggers `.github/workflows/deploy.yml`, which executes:
1. **Checkout Code:** Clones the repository onto the GitHub runner.
2. **Docker Build & Push:** Authenticates with Docker Hub and pushes `nukalarani/snake-game:latest`.
3. **Kubernetes Deployment:** Copies `k8s.yaml` to the EC2 host via `scp` and runs `/usr/local/bin/kubectl apply` and `kubectl rollout restart deployment/snake-game`.

### Play the Live Game
Open your browser and navigate to:
```text
http://<EC2_HOST>:30082
```

---

## Step 4: Kubernetes Verification & Scaling

SSH into the EC2 node to inspect pods, test horizontal scaling, or verify self-healing:

```bash
# Check running pods and NodePort service
kubectl get pods
kubectl get svc

# Scale horizontally from 2 to 4 replicas
kubectl scale deployment/snake-game --replicas=4
kubectl get pods

# Scale back down to 2 replicas
kubectl scale deployment/snake-game --replicas=2
```

---

## Cleanup (AWS Cost Management)

Destroy all AWS resources when testing is complete to prevent idle charges:

```bash
cd terraform
terraform destroy -auto-approve
```
