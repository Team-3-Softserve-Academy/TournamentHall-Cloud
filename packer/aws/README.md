# Packer - AWS AMIs

## Purpose

This directory contains HashiCorp Packer files for building minimal, optimized AWS AMIs for the TournamentHall cloud infrastructure.

Custom images remove unnecessary background services and pre-install required by target application dependencies, reducing CPU and RAM.

---

## Requirements

Before running Packer commands, ensure the following requirements are met:

### 1. Install Packer

Install HashiCorp Packer for your operating system by following the [official Packer installation guide](https://developer.hashicorp.com/packer/install).

### 2. Configure AWS Credentials

Obtain your access keys from your **AWS account** with permissions to manage EC2 instances and AMIs, then export them in your shell:

```bash
export AWS_ACCESS_KEY_ID="YOUR_ACCESS_KEY_ID"
export AWS_SECRET_ACCESS_KEY="YOUR_SECRET_ACCESS_KEY"
```

---

## Usage

### 1. Build the Golden Image

**Note:** Base ami ids in AWS are region-specific. In the build for our project was used a free-tier ubuntu server minimal image for `eu-north-1`. If you want to set your region to any different from `eu-north-1`, you should also found new base ami for the golden image.

```bash
packer init packer/aws/golden-image/
packer build packer/aws/golden-image/
```

Copy the resulting **AMI ID** from the Packer output.

### 2. Build Application Images

Paste the Golden Image AMI ID into `packer/aws/images/var.auto.pkrvars.hcl` as `source_ami`, then run:

```bash
packer init packer/aws/images/
packer build packer/aws/images/
```

### 3. Deploy AMIs to Infrastructure

1. Open the terraform configuration directory `terraform/env_setup` and update the ami ids for the rebuilt roles (`app`, `nginx`, `database`, `consul`).
2. Apply Terraform changes, using `terraform apply` command - terraform will build new EC2 instances with created AMIs.
3. Run Ansible provisioning, using `ansible-playbook site.yaml` command.

---

## Variables

**`source_ami`**
Base AMI ID used as the starting point for the build of golden image. In my case, this is a free-tier official Ubuntu AMI (`ami-072041e077e3ad7fb` for `us-east-1` region). And for images, this variable should point to the ami id of `golden-image`.

**`region`**
AWS region where Packer launches the builder EC2 instance and registers the resulting AMI.

**`instance_type`**
Type of the EC2 instance used during the image build process.

**`ssh_username`**
SSH username packer uses to connect to the builder instance and execute provisioners.

**`ssh_private_key_file`**
Local path to the private SSH key corresponding to the public key build into `packer/aws/golden-image/http/user-data`.
