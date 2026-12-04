# Disaster recovery

This is the plan for when something breaks badly. It's written for this project as it is now, and it's short on purpose.

## What could go wrong

1. The Cloud Run service breaks or gets deleted
2. The database gets corrupted, deleted or the data is wrong
3. The static files bucket gets emptied by mistake
4. A whole Google region goes down
5. Someone loses the Terraform state
6. A bad deploy goes live

## What each piece needs

**The app (Cloud Run).** Nothing to back up, because it holds no data. The code is in GitHub and every build is saved in Artifact Registry with the commit id as its tag. To get it back, run `terraform apply` and deploy the last good image.

**A bad deploy.** Cloud Run keeps old revisions. Send traffic back to the previous one in the console or with `gcloud run services update-traffic`. That takes about a minute and needs no rebuild.

**The database (Cloud SQL).** This is the only part with real data, so it matters most.
- Automatic daily backups and point-in-time recovery are turned on in the Terraform (`backup_configuration` in `terraform/database/main.tf`). Backups run at 2am and binary logs let me restore to a chosen minute.
- Restore from a backup into a new instance, then point the app at it.
- Test a restore once in a while. A backup that has never been restored is only a guess.

**The static files (bucket).** Turn on object versioning so a deleted or overwritten file can be brought back. The original files should also live in the git repo or the build, so the bucket can be filled again from scratch.

**The Terraform state.** It lives in a Google bucket, and that bucket should have versioning on. If the state is lost, the resources can be brought back with `terraform import`, but it's slow and painful, so don't lose it.

**A region going down.** Right now everything is in us-central1, so if the region goes down, the site goes down. That's a risk I'm accepting for this project. To fix it, I would:
- Add a read replica or a backup copy of the database in a second region
- Deploy the same Cloud Run service in the second region
- Put both behind the load balancer, which can send traffic to the one that's healthy

## Targets

These are rough numbers I'd aim for, not things I've measured.

- Recovery time (how long we can be down): 1 hour for the app, 4 hours for the database
- Recovery point (how much data we can lose): 24 hours with daily backups, a few minutes with point-in-time recovery turned on

## Order of recovery

1. Check what actually broke before touching anything
2. If it was a bad deploy, roll back the revision
3. If the infrastructure is gone, run `terraform apply`
4. Restore the database from the latest backup
5. Deploy the last good image
6. Check the home page and `/health`
7. Write down what happened and what to change

## What I'd add with more time

- Alerts so we find out before the users do
- A written checklist someone else could follow at 3 in the morning
- A practice run every few months
- Keeping the Terraform state and database backups in a separate project, so one mistake can't delete everything