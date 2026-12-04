
# Extra things

These are some extra things I added to the project apart from what was required.

## In the app

- Added a `/health` page that returns `ok`. It can be used to check if the application is running.
- Added an `APP_ENV` variable to show which environment the application is running in.

## In Terraform

- The load balancer sends `/static/*` requests to the storage bucket and sends other requests to Cloud Run.
- The bucket allows public read access so website files can be viewed.
- The database password has no default value. I used `sensitive` and pass it through `TF_VAR_db_password` instead of saving it in Git.
- Added `ignore_changes` to the Cloud Run image so Terraform doesn't replace the image deployed by GitHub Actions.
- Separated the Terraform files into smaller folders: `storage`, `database`, `run` and `balancer`.
- Ran `terraform validate` and `terraform fmt` to check and format the code.

## In the pipeline

- The deployment job waits until the PHP tests pass.
- Each Docker image uses the Git commit ID as its tag, making it easier to know which version is running and go back to an older one.

## In the script

- The script accepts `dev` or `prod` as an argument.
- It saves its output and the time of each message in `scripts/ip.log`.
- It shows an error if gcloud is not installed or if it cannot find the IP address.

## Safety

I added `.gitignore` to prevent files like Terraform state, `.tfvars`, `.env`, `key.json` and logs from being pushed to GitHub.

I also added `.terraform/` after accidentally including its large provider files in Git. GitHub rejected the push because of the file size.

## Things I haven't done yet

- No deployment to a real Google Cloud project because I don't have billing enabled.
- No HTTPS because I haven't set up a domain name.
- Cloud Build, Workload Identity and Terraform Cloud are not configured.
- The pipeline currently uses a service account key stored in GitHub Secrets. I know this is not the best option, but it was the approach I used for this project.
