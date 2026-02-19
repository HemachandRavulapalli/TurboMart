# ⚡ TurboMart: Microservices Quick Commerce

[![Flutter](https://img.shields.io/badge/Flutter-3.19-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev/)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.109-009688?style=for-the-badge&logo=fastapi&logoColor=white)](https://fastapi.tiangolo.com/)
[![MongoDB](https://img.shields.io/badge/MongoDB-6.0-47A248?style=for-the-badge&logo=mongodb&logoColor=white)](https://www.mongodb.com/)
[![Docker](https://img.shields.io/badge/Docker-25.0-2496ED?style=for-the-badge&logo=docker&logoColor=white)](https://www.docker.com/)
[![Kubernetes](https://img.shields.io/badge/Kubernetes-1.29-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white)](https://kubernetes.io/)

> **A blazing fast, microservices-based quick commerce application built for scalability and modern deployment.**

---

## 🏗 System Architecture

TurboMart is engineered using a **Microservices Architecture**, ensuring decoupled, scalable, and independently deployable services.

```mermaid
graph TD
    User((User)) -->|HTTP/REST| API_Gateway[Client App / API Gateway]
    
    subgraph "Microservices Cluster"
        API_Gateway -->|Auth| US[User Service :8001]
        API_Gateway -->|Catalog| PS[Product Service :8002]
        API_Gateway -->|Checkout| CS[Cart Service :8003]
        API_Gateway -->|Tracking| DS[Delivery Service :8004]
        
        CS -.->|Inter-Service| PS
        CS -.->|Inter-Service| DS
        
        US --- DB1[(User DB)]
        PS --- DB2[(Product DB)]
        CS --- DB3[(Cart/Order DB)]
        DS --- DB4[(Delivery DB)]
    end
```

### 🧩 Services Breakdown

| Service | Technology | Port | Responsibility |
| :--- | :--- | :--- | :--- |
| **User Service** | FastAPI + MongoDB | `8001` | Authentication (JWT), Registration, Profiles |
| **Product Service** | FastAPI + MongoDB | `8002` | Product Catalog, Categories, Search |
| **Cart Service** | FastAPI + MongoDB | `8003` | Cart Management, Order Placement |
| **Delivery Service** | FastAPI + MongoDB | `8004` | Order Tracking, Status Updates |

---

## 🚀 Getting Started

### Prerequisites
- **Docker & Docker Compose** (Recommended)
- **Flutter SDK** (For Frontend)

### 1️⃣ Run the Backend (Docker)
Spin up the entire infrastructure with a single command:

```bash
docker-compose up --build
```
> This will start all 4 microservices + MongoDB instance.

### 2️⃣ Run the Frontend (Flutter)
Launch the mobile application:

```bash
cd frontend
flutter pub get
flutter run
```

---

## 📱 Application Flow

1.  **Authentication**: Secure Registration & Login flow.
2.  **Browse**: View products by category with real-time availability.
3.  **Cart**: Add/Remove items, view dynamic totals.
4.  **Checkout**: Seamless order placement mechanism.
5.  **Track**: Live order status updates (Placed -> Out for Delivery -> Delivered).

---

## ☸️ Kubernetes Deployment

TurboMart is K8s-ready. Deploy to your cluster using the manifests in `/k8s`.

```bash
kubectl apply -f k8s/mongo.yaml
kubectl apply -f k8s/user.yaml
kubectl apply -f k8s/product.yaml
kubectl apply -f k8s/cart.yaml
kubectl apply -f k8s/delivery.yaml
```

---

## 🛠 Tech Stack Details

-   **Backend**: Python 3.11, FastAPI, Uvicorn
-   **Database**: MongoDB (NoSQL)
-   **Frontend**: Flutter (Dart), Provider via State Management
-   **DevOps**: Docker, Docker Compose, Kubernetes

---

## 👨‍💻 Author

**Hemachand Ravulapalli** - *Full Stack Engineer*

---
*Built with ❤️ for the Quick Commerce Revolution.*
