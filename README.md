# Overview

This repository contains the Infrastructure as Code and automation configurations used to provision, configure, and manage the application's AWS infrastructure and CI/CD environment.

The project combines Terraform, Packer, Ansible, and Jenkins to automate infrastructure provisioning, machine image creation, server configuration, and application deployment

## Repository Structure

```text
.
├── ansible/       # Server configuration and application provisioning
├── jenkins/       # CI/CD pipelines
├── packer/        # AWS and Jenkins machine image creation
└── terraform/     # AWS infrastructure provisioning
```

## Components

- **Terraform**: Provisions and manages AWS infrastructure, including networking, compute resources, security groups, and IAM configuration. Supports separate application environments and dedicated Jenkins infrastructure.

- **Packer**: Builds custom AMIs for application infrastructure and Jenkins, providing consistent and preconfigured machine images for deployments.

- **Ansible**: Automates server configuration and application provisioning, including web servers, databases, Consul and storage.

- **Jenkins**: Provides CI/CD automation through pipelines for infrastructure provisioning and destruction, integrating Terraform and Ansible into the deployment workflow.

## Infrastructure Overview

The AWS infrastructure is divided into two main environments:

- Application Infrastructure: Hosts the application and its supporting services.

- CI/CD Infrastructure: Hosts Jenkins and its supporting resources.

Both environments operate in separate VPCs connected through VPC peering. The application infrastructure uses public and private subnets to separate externally accessible services from internal components.

## Deploying infrastructure
### Prerequisits:
- AWS account created and configured
- Terraform installed loally
###
