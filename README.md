# Tournament-Hall Cloud Infrastructure

This repository contains the Infrastructure as Code and automation configurations used to provision, configure, and manage the [Tournament-Hall](https://github.com/Team-3-Softserve-Academy/TournamentHall) application's AWS infrastructure and CI/CD environment.

The project combines **Terraform**, **Packer**, **Ansible**, and **Jenkins** to automate infrastructure provisioning, machine image creation, server configuration, and application deployment.

## Project Layout

```text
.
├── ansible/       # Playbooks and roles for server configuration and application provisioning
├── jenkins/       # CI/CD pipeline definitions for infrastructure and configuration automation
├── packer/        # HCL templates for building custom AWS AMIs for application nodes and Jenkins
└── terraform/     # Modular Terraform configurations for AWS account setup, Jenkins, and app environments
```

## Components

* **Terraform:** Provisions and manages AWS infrastructure, including networking, compute resources and security groups. Supports isolated application environments (`dev` and `prod`) and dedicated Jenkins infrastructure.
* **Packer:** Builds custom Amazon Machine Images for application services and the Jenkins controller, ensuring consistent, preconfigured machine images for deployments.
* **Ansible:** Automates server configuration and application provisioning across web servers, database, Consul, and nginx nodes.
* **Jenkins:** Orchestrates CI/CD automation through pipelines for infrastructure provisioning and configuration management, integrating Terraform and Ansible into a unified workflow.

## Infrastructure Overview

The AWS environment is divided into two isolated Virtual Private Clouds (VPCs) connected via **VPC Peering**:

* **Application Infrastructure:** Hosts the Tournament-Hall application and its supporting services, utilizing public and private subnets to separate externally accessible endpoints from internal backend components.
* **CI/CD Infrastructure:** Hosts the Jenkins controller and its supporting AWS resources.

## Prerequisites
> **Note:** This repository is intended for internal team use and relies on preconfigured AWS resources and shared secrets. Before getting started, ensure a team member has provisioned your AWS user account and provided you with the required credentials.

Before deploying the infrastructure, ensure you have the following tools installed on your local machine:

* [AWS CLI](https://aws.amazon.com/cli/) (configured with valid credentials)
* [AWS Session Manager Plugin](https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager-working-with-install-plugin.html)
* [Terraform](https://www.terraform.io/)
* [Packer](https://www.packer.io/)

You will also need the following access and secrets from a team member:

* Access to the target **AWS Account**
* **Packer/Ansible Private SSH Key** (for building AMIs and provisioning EC2 instances)
* **Ansible Vault Password** (for decrypting sensitive configuration variables)


## Deploying the Infrastructure

### 1. Build Custom AMIs with Packer

1. Follow the detailed instructions in the dedicated README inside the `packer/` directory (`packer/README.md`) to build the required application and Jenkins AMIs.

### 2. Prepare the AWS Account

1. Navigate to the account setup directory:

   ```bash
   cd terraform/account_setup
   ```
2. Initialize Terraform and create an S3 bucket that will hold Terraform state for the project

   ```bash
   terraform init
   terraform apply
   ```

### 3. Launch the Jenkins Instance

1. Navigate to the Jenkins Terraform directory:

   ```bash
   cd ../jenkins_setup
   ```
2. Initialize Terraform and provision the Jenkins EC2 instance:

   ```bash
   terraform init
   terraform apply
   ```
3. Once `terraform apply` completes successfully, retrieve the newly created Jenkins instance ID from the AWS Console to connect to it via AWS Session Manager

## Configuring Jenkins & Provisioning

### 1. Connect to Jenkins via AWS Session Manager

1. Start an SSM port-forwarding session to securely tunnel Jenkins to your local machine:

   ```bash
   aws ssm start-session --target <INSTANCE_ID> \
                         --document-name AWS-StartPortForwardingSession \
                         --parameters '{"portNumber":["8080"],"localPortNumber":["8080"]}'
   ```
2. Open <http://localhost:8080> in your browser.

### 2. Unlock Jenkins

1. Open a separate terminal and retrieve the initial administrator password via SSM:

   ```bash
   aws ssm start-session --target <INSTANCE_ID> \
                         --document-name AWS-StartInteractiveCommand \
                         --parameters '{"command":["sudo cat /var/lib/jenkins/secrets/initialAdminPassword"]}'
   ```
2. Paste the password into the Jenkins setup wizard, click **Install suggested plugins**, and create your administrator user.

### 3. Install and Configure the Ansible Plugin

1. Navigate to **Manage Jenkins** -> **Plugins** -> **Available plugins**, search for **Ansible**, and install it.
2. Navigate to **Manage Jenkins** -> **Tools** -> **Ansible installations** and click **Add Ansible**:
   * **Name:** `ansible`
   * **Path to ansible executables directory:** `/usr/bin`
3. Click **Save**.

### 4. Add SSH Credentials

1. Navigate to **Manage Jenkins** -> **Credentials** -> **System** -> **Global credentials** and click **Add Credentials**.
2. Configure the credential with the following details:
   * **Kind:** SSH Username with private key
   * **ID:** `ansible-ssh-key`
   * **Username:** `ansible`
   * **Private Key:** Select **Enter directly** and paste the Ansible private key (matching the public key baked into the custom AMIs).
3. Click **Create**.

### 5. Add Ansible Vault Password Credential

1. Navigate to **Manage Jenkins** -> **Credentials** -> **System** -> **Global credentials** and click **Add Credentials**.
2. Configure the credential with the following details:
   * **Kind:** Secret text
   * **ID:** `ansible-vault-password`
   * **Secret:** Enter the Ansible Vault password.
3. Click **Create**.

### 6. Create and Run the Deployment Pipelines

You will need to create two separate Jenkins pipelines - one to provision the AWS infrastructure with Terraform, and a second to configure the servers with Ansible.

#### A. Infrastructure Provisioning Pipeline (Terraform)

1. From the Jenkins dashboard, click **New Item**, enter a job name, select **Pipeline**, and click **OK**.
2. Scroll to the **Pipeline** section and configure it as follows:
   * **Definition:** Pipeline script from SCM
   * **SCM:** Git
   * **Repository URL:** `https://github.com/Team-3-Softserve-Academy/TournamentHall-Cloud.git`
   * **Branch Specifier:** `*/main`
   * **Script Path:** `jenkins/apply_jenkinsfile`
3. Click **Save**, then click **Build with Parameters** and select the target environment (`dev` or `prod`) to provision the AWS infrastructure.

#### B. Configuration Management Pipeline (Ansible)

1. Once the Terraform pipeline finishes, return to the Jenkins dashboard, click **New Item**, enter a job name, select **Pipeline**, and click **OK**.
2. Scroll to the **Pipeline** section and configure it as follows:
   * **Definition:** Pipeline script from SCM
   * **SCM:** Git
   * **Repository URL:** `https://github.com/Team-3-Softserve-Academy/TournamentHall-Cloud.git`
   * **Branch Specifier:** `*/main`
   * **Script Path:** `jenkins/ansible_provisioning.pipeline`
3. Click **Save**, then click **Build Now** to configure the newly deployed EC2 instances and launch the application.

## Accessing the Application

Once the Ansible provisioning pipeline completes successfully, visit the deployed application at: **<https://tournamenthall.abrdns.com/>**
