# 🎬 Audio & Video Application using Kubernetes

This project demonstrates how to deploy separate **Audio** and **Video** applications on a Kubernetes cluster and expose them using Kubernetes Services and an **NGINX Ingress Controller**.

The project uses Kubernetes Deployments for running the applications, LoadBalancer Services for exposing them, and an Ingress resource for routing traffic based on URL paths.

---

## 🚀 Project Overview

The application contains two services:

- 🎥 Video Service
- 🎵 Audio Service

The NGINX Ingress Controller routes incoming requests based on the URL path:

```text
/video  → Video Service
/audio  → Audio Service
