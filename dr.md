
# Disaster recovery

This explains what I would do if something goes wrong with the project and how I would get it working again.

## Things that could go wrong

1. The Cloud Run service stops working or gets deleted.
2. The database gets damaged or some data is lost.
3. Files in the storage bucket get deleted by mistake.
4. The Google Cloud region becomes unavailable.
5. The Terraform state file gets lost.
6. A new deployment causes problems.

## How to recover each part

**Cloud Run (application)**

The application does not store important data, so there is nothing to back up here. The code is already on GitHub, and the Docker images are stored in Artifact Registry.

If the service stops working, I can run `terraform apply` and deploy the last working image again.

**Bad deployment**

If a new version causes problems, I can switch back to an older Cloud Run revision. This can be done from the Google Cloud console or by using:

```bash
gcloud run services update-traffic
```

There is no need to build the image again.

**Cloud SQL (database)**

This is the most important part because it contains the application data.

- Enable automatic daily backups and point-in-time recovery. I have not added this to my Terraform configuration yet, so backups are not currently set up.
- If data is lost, restore a backup into a new database instance and connect the application to it.
- Test the backups sometimes to make sure they can actually be restored.

**Storage bucket (static files)**

Enable object versioning so deleted or replaced files can be recovered. I would also keep copies of the original files in GitHub or in the application build.

**Terraform state**

The state file is stored in a Google Cloud bucket. I would enable versioning on that bucket so an older copy can be recovered if needed.

If the state is lost, I can use `terraform import` to bring the existing resources back into Terraform, but this can take time.

**If a Google Cloud region goes down**

At the moment, everything is running in `us-central1`. This means the whole website could become unavailable if that region goes down.

To improve this, I would:

- Keep a database replica or backup in another region.
- Deploy the Cloud Run service in that region too.
- Configure the load balancer to send traffic to the available service.

## Recovery targets

These are the recovery times I would aim for. They have not been tested yet.

- Application: 1 hour.
- Database: 4 hours.
- Data loss with daily backups: up to 24 hours.
- Data loss with point-in-time recovery: a few minutes.

## Steps to follow during recovery

1. Find out what caused the problem.
2. If a deployment caused it, switch back to the previous revision.
3. If the infrastructure is missing, run `terraform apply`.
4. Restore the database from the latest backup if necessary.
5. Deploy the last working Docker image.
6. Test the home page and `/health`.
7. Record what happened and what needs to be fixed.

## Things I would improve later

- Add alerts to know when something goes wrong.
- Prepare a simple recovery guide that another person can follow.
- Test the recovery process every few months.
- Store Terraform state and database backups in a separate Google Cloud project to protect them if the main project has problems.
