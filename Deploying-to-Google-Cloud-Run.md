# Deploying Containers in the Cloud

Deploying containers in the cloud can be be complex, and when done at scale,
needs complex orchestration tools (e.g. Kubernetes).

Cloud providers such as [Microsoft](https://azure.microsoft.com/en-au/services/app-service/)
and [Google](https://cloud.google.com/run) provide products
to make it much easier to deploy containers for various values of scale.

This module briefly shows how this type of platform works.
We are going to take some of the code we used in a previous example
([FileSetA](https://github.com/dockerfornovices/DockerSimpleDemo/tree/main/FileSetA))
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
   GCP_PROJECT_ID="project-cloudrun-314707"
   ```

   NOTE: Substitute your own project ID in the appropriate place.

4. In the "Billing" menu make sure that billing is set up and the current project has billing enabled

   Google provides a free tier of service for Cloud Run and so you should not be charged for the following activity,
   but you should check the current state of your account to verify this

## Install the Google Cloud SDK

You can [install](https://cloud.google.com/sdk/docs/install) the SDK locally, but now that we haz mad Docker skillz, let's
use a Docker [image](https://cloud.google.com/sdk/docs/downloads-docker) instead

Set up an alias for the `gcloud` command that runs via Docker

```
alias gcloud='docker run --workdir=/tmp/work --user cloudsdk:cloudsdk \
-e CLOUDSDK_CONFIG=/home/cloudsdk \
--mount "type=volume,source=gcloud-config,target=/home/cloudsdk" \
--mount "type=bind,source=$PWD,target=/tmp/work" \
--rm -it gcr.io/google.com/cloudsdktool/cloud-sdk:slim gcloud'
```

In PowerShell use a function

```
Function gcloud {docker run --workdir=/tmp/work --user cloudsdk:cloudsdk `
-e CLOUDSDK_CONFIG=/home/cloudsdk `
--mount "type=volume,source=gcloud-config,target=/home/cloudsdk" `
--mount "type=bind,source=$PWD,target=/tmp/work" `
--rm -it gcr.io/google.com/cloudsdktool/cloud-sdk:slim gcloud $Args}
```

## Authenticate the SDK with your account credentials

This may take some time to pull down the Docker image on the first run

```
gcloud init
```

Follow the prompts. Afterwards the SDK config information is stored in the named volume `gcloud_config` for later reuse.
If you have different Google accounts then it's easy to modify the alias to use separate volumes for each account.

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
gcloud run deploy --image=gcr.io/${GCP_PROJECT_ID}/demo-server --port 8000 --platform=managed --region=us-central1 --allow-unauthenticated demo-server
```

This will print the service URL.

NOTE:

1. Substitute your own project ID in the appropriate place.
2. We must specify a region in which to run the container. `us-central1` is good choice for testing
3. The `--port` option tells Cloud run expose that internal port as 443
4. The service can be accessed by anyone on the internet (`--allow-unauthenticated`)

More information at https://cloud.google.com/sdk/gcloud/reference/run/deploy

## Test

```
curl https://<service-url>/people
```
and we should see something like

```
[{"ID":"1","Firstname":"John","lastname":"Doe","address":{"city":"City X","state":"State X"}},{"ID":"2","Firstname":"Koko","lastname":"Doe","address":{"city":"City Z","state":"State Y"}}]
```
## Tidy Up

```
gcloud run services delete --platform=managed --region=us-central1 demo-server
```

Notes:

1. We got TLS for free. No setup required
2. The 8000 port was mapped to 443 for us
