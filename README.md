This is a simple project using Terraform with GCP.
We deploy a static website to GCP using Terraform. This is the GitHub repo containing the code both for the static website and Terraform as Infrastructure as Code.

You need to add your GCP variables by creating a file <b>terraform.tfvars</b>
Add your json file of api key to the project

## Architecture

![GCP with Terraform](assets/GCP-Terraform.png)

## Code

The Terraform code is available under the `infra` directory. And the website code is available under the `website` directory.
