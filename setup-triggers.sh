#!/usr/bin/env bash
# إنشاء الـ Triggers لبروكسي واحد - كرر لكل بروكسي
set -euo pipefail

PROJECT=my-gcp-project
REPO_OWNER=my-github-org
REPO_NAME=apigee-proxies
PROXY=hello-proxy
SA="projects/${PROJECT}/serviceAccounts/apigee-cicd@${PROJECT}.iam.gserviceaccount.com"

# dev: أي merge على main يعمل deploy تلقائي
gcloud builds triggers create github \
  --project="$PROJECT" --name="${PROXY}-dev" \
  --repo-owner="$REPO_OWNER" --repo-name="$REPO_NAME" \
  --branch-pattern='^main$' \
  --included-files="proxies/${PROXY}/**" \
  --build-config=cloudbuild.yaml \
  --service-account="$SA" \
  --substitutions="_ORG=${PROJECT},_ENV=dev,_PROXY=${PROXY},_APIGEE_HOST=api-dev.example.com"

# test: tag زي hello-proxy-v1.2.0-rc
gcloud builds triggers create github \
  --project="$PROJECT" --name="${PROXY}-test" \
  --repo-owner="$REPO_OWNER" --repo-name="$REPO_NAME" \
  --tag-pattern="^${PROXY}-v.*-rc$" \
  --build-config=cloudbuild.yaml \
  --service-account="$SA" \
  --substitutions="_ORG=${PROJECT},_ENV=test,_PROXY=${PROXY},_APIGEE_HOST=api-test.example.com"

# prod: tag نهائي + موافقة يدوية قبل التشغيل
gcloud builds triggers create github \
  --project="$PROJECT" --name="${PROXY}-prod" \
  --repo-owner="$REPO_OWNER" --repo-name="$REPO_NAME" \
  --tag-pattern="^${PROXY}-v[0-9.]+$" \
  --build-config=cloudbuild.yaml \
  --service-account="$SA" \
  --require-approval \
  --substitutions="_ORG=${PROJECT},_ENV=prod,_PROXY=${PROXY},_APIGEE_HOST=api.example.com"
