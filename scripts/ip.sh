#!/bin/bash
env=$1
log=scripts/ip.log

say() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') $1" | tee -a "$log"
}

if [ -z "$env" ]; then
    echo "Please give an environment, for example: bash scripts/ip.sh dev"
    exit 1
fi

if [ "$env" = "dev" ]; then
    project="project-id-dev"
elif [ "$env" = "prod" ]; then
    project="project-id"
else
    say "Unknown environment: $env. Use dev or prod"
    exit 1
fi

if ! command -v gcloud > /dev/null 2>&1; then
    say "gcloud is not installed"
    exit 1
fi
say "Getting the IP address for $env"

ip=$(gcloud compute addresses describe web-ip \
    --global \
    --project "$project" \
    --format="value(address)" 2>> "$log")

if [ $? -ne 0 ] || [ -z "$ip" ]; then
    say "Could not get the IP address. Check $log"
    exit 1
fi

say "The IP address for $env is $ip"
echo "$ip"