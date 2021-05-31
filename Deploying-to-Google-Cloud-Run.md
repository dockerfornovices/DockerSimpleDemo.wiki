# Deploying Containers in the Cloud

Deploying containers in the cloud can be be complex at scale,
and uses complex orchestration tools (i.e. Kubernetes).

Recently cloud providers such as [Microsoft](https://azure.microsoft.com/en-au/services/app-service/)
and [Google](https://cloud.google.com/run) have provided tools
to make it much easier to deploy containers at scale.

This bonus module breifly shows how this type of platform works.
We are going to take some of the code we used in previous examples
and deploy it to the cloud using Google Cloud Run.

Running on Google Cloud Run provides the following benefits

1. Secure SSL traffic provided out of the box. No need to obtain a public certificate

2. Zero admin and always up. The service, once working, requires no further maintenance.

## Setting up a GCP project

We assume you already have an account with Google, for example you use GMail.

1. Login into the Google Cloud console at https://console.cloud.google.com/

2. Make sure you have a project selected. If not create one via the "New Project" button

3. Make a note of the project ID (e.g. `project-cloudrun-314707`). For the examples below to work run the command

   ```
   GCP_PROJECT_ID=project-cloudrun-314707
   ```

4. In the "Billing" menu make sure that billing is set up and the current project has billing enabled

   Google provides a free tier of service for Cloud Run and so you should not be charged for the following activity,
   but you should check the current state of your account to verify this

5. In the "APIs & Services" menu enable the `Cloud Build API` and `Cloud Run API` (each can take a few minutes to provision)

## Install the Google Cloud SDK

You can [install](https://cloud.google.com/sdk/docs/install) the SDK locally, but now that we haz mad Docker skillz, let's
use a Docker [image](https://cloud.google.com/sdk/docs/downloads-docker) instead

Set up an alias for the `gcloud` command that runs via Docker

```
alias gcloud="docker run --workdir=/home/cloudsdk/work --user cloudsdk:cloudsdk \
--mount type=bind,source=$PWD,target=/home/cloudsdk/work \
--mount type=volume,source=gcloud_config,target=/home/cloudsdk/.config \
--rm -ti gcr.io/google.com/cloudsdktool/cloud-sdk:slim gcloud"
```

## Authenticate the SDK with your account credentials

This may take some time to pull down the Docker image on the first run

```
gcloud init
```

Follow the prompts. Afterwards the SDK config information is stored in the named volume `gcloud_config` for later reuse.

## Enable the required APIs

```
gcloud services enable cloudapis.googleapis.com cloudbuild.googleapis.com
```

## Build your image on the Google Cloud

```

gcloud builds submit FileSetA --tag gcr.io/${GCP_PROJECT_ID}/demo-server
```

NOTE: Substitute your own project ID in the appropriate place.


## Deploy your Image to a Gooogle Cloud service

Note.This also creates a new Cloud run service if required

```
gcloud run deploy  --image=gcr.io/${GCP_PROJECT_ID}/demo-server --port 8000 --platform=managed --region=us-central1 --allow-unauthenticated demo-server
```
