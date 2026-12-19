# Infrastructure Automation

[![CI](https://github.com/jainilpatelwork-lgtm/infrastructure-automation/actions/workflows/ci.yml/badge.svg)](https://github.com/jainilpatelwork-lgtm/infrastructure-automation/actions/workflows/ci.yml)

[![CI](https://github.com/jainilpatelwork-lgtm/infrastructure-automation/actions/workflows/ci.yml/badge.svg)](https://github.com/jainilpatelwork-lgtm/infrastructure-automation/actions/workflows/ci.yml)
Terraform builds two Linux servers, and Ansible configurees them. It runs locally with containers, and the same workflow applies to cloud servers.

    Terraform (Docker provider)  ->  network + 2 SSH-enabled servers
    Ansible (over SSH)           ->  nginx + a page for each server

## What it does
- **Terraform** builds a server image, creates a network and starts `web1` and `web2`, each with an SSH port and an HTTP port on localhost
- **Ansible** installs nginx, deploys a page from a template, and checks both sites
- Running the playbook twice changes nothing the second time (idempotent)

## Requirements
Docker (or Podman with the Docker emulation and its socket enabled), Terraform and Ansible.

## Run it
Create an SSH key used only for this lab:

    ssh-keygen -t ed25519 -N "" -f ~/.ssh/infra_demo

Create the servers:

    terraform init
    terraform apply

Configure them:

    ansible web -m ping
    ansible-playbook site.yml

Open http://localhost:8081 and http://localhost:8082.

Remove everything:

    terraform destroy

## Notes
- The default Docker socket in `main.tf` is for rootless Podman. Change it with `-var docker_host=unix:///var/run/docker.sock` for regular Docker.
- Containers have no systemd, so the playbook starts nginx directly.
- State files and keys are not committed.

**[Infrastructure Automation](https://github.com/jainilpatelwork-lgtm/infrastructure-automation)**: Terraform builds two servers and Ansible configures them, with CI validation.
