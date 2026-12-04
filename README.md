
# devops-test

This is a small PHP website DevOps project. It uses Docker, Nginx, PHP-FPM, MySQL and Google Cloud. I used Terraform to set up the infrastructure and GitHub Actions CI/CD, to run tests and handle deployment.

## Project structure

- `app/` - The PHP application, The Dockerfile and the Nginx configuration
- `tests/` - PHP test files
- `terraform/` - files for storage, database, Cloud Run and load balancer
- `scripts/ip.sh` - gets the public IP address
- `.github/workflows/main.yml` - GitHub Actions workflow
- `dr.md` - disaster recovery plan
- `extra.md` - additional information

## Testing

I could not deploy the project fully to Google Cloud because I don't have a payment card to activate billing.

I was still able to test some parts locally:

- Docker builds and runs the application.
- The home page works.
- The `/health` page returns `ok`.
- Both PHP tests pass locally and in GitHub Actions.
- Terraform validation passes.

I havent run `terraform apply` on a real Google Cloud project yet. The deployment job also needs valid Google Cloud credentials.

## Run the application

Make sure Docker is installed, then run:

```bash
docker build -t devops-test ./app
docker run -p 8080:8080 devops-test
```

Open `http://localhost:8080` to see the website.

For the health check, visit `http://localhost:8080/health`.

## Run the tests

```bash
php tests/home.php
php tests/alive.php
```

The tests will show PASS or FAIL.

If PHP is not installed, you can run one of the tests with Docker:

```bash
docker run --rm -v "${PWD}:/code" -w /code php:8.2-cli php tests/home.php
```

## Terraform setup

You need Terraform, Google Cloud CLI and a Google Cloud project with billing enabled.

1. Log in to Google Cloud:

```bash
gcloud auth application-default login
```

2. Enable Cloud Run, Cloud SQL Admin, Compute Engine and Artifact Registry APIs.
3. Create a bucket for Terraform state and add its name to `terraform/backend.tf`.
4. Update the project ID and bucket name in `terraform/variables.tf`.
5. Set the database password in PowerShell:

```powershell
$env:TF_VAR_db_password = "your-password"
```

6. Run Terraform:

```bash
cd terraform
terraform init
terraform plan
terraform apply
```

When you finish testing, run `terraform destroy` to remove the resources and avoid unnecessary charges.

To validate the code without connecting to Google Cloud:

```bash
terraform init -backend=false
terraform validate
```

## GitHub Actions

The workflow runs whenever I push code to the `main` branch.

It first runs the PHP tests. If they pass, it builds the Docker image, pushes it to Artifact Registry and deploys it to Cloud Run.

You need to add these two secrets in GitHub under Settings → Secrets and variables → Actions:

- `GCP_PROJECT` - your Google Cloud project ID.
- `GCP_KEY` - your Google Cloud service account JSON key.

## Get the website IP

The load balancer has the public IP address, not Cloud Run.

Run:

```bash
bash scripts/ip.sh dev
```

You can use `dev` or `prod`. The project IDs are set inside the script. The results are also saved in `scripts/ip.log`.

## Open the website

After Terraform creates the resources, get the IP address with:

```bash
terraform output load_balancer_ip
```

Open `http://THAT-IP` in your browser.

The load balancer may take a few minutes to start working. Requests to `/static/` go to the storage bucket, while other requests go to the application.

## Problems I faced

- PowerShell doesn't have the `touch` command, so I used `New-Item`.
- My first `index.php` file was empty, so I had to rewrite it and rebuild the image.
- I made a mistake when setting my Git remote URL and fixed it with `git remote set-url`.
- I renamed some Terraform resources but forgot to update all their references. `terraform validate` helped me find the mistakes.
- I accidentally included the `.terraform` folder in Git, which made pushing the project difficult. I added it to `.gitignore` and cleaned up my local commits.

## Future improvements

Some things I would like to add later:

- HTTPS and a domain name.
- Secret Manager for the database password.
- A private connection to the database.
- Monitoring and alerts.
- Separate development and production projects.
- Terraform plan checks on pull requests.
- Workload Identity instead of a JSON key.
- Cloud Armor.
- Automatic database backups.

See `dr.md` for the disaster recovery plan.
