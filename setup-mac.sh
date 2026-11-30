#!/bin/bash
# LearnSpace one-shot setup for Mac
# Run from inside the learnspace folder:   bash setup-mac.sh

set -e
cd "$(dirname "$0")"

step() { echo; echo "==== $1 ===="; }

step "1/5 Checking Docker"
if ! docker info > /dev/null 2>&1; then
  echo "❌ Docker is not running. Open Docker Desktop, wait for 'Engine running', then run this script again."
  exit 1
fi
echo "✅ Docker is running ($(docker --version))"

step "2/5 Building and testing the website image"
docker rm -f test-site > /dev/null 2>&1 || true
docker build -t learnspace .
docker run -d --name test-site -p 8000:80 learnspace > /dev/null
sleep 3
if curl -s http://localhost:8000 | grep -q "LearnSpace"; then
  echo "✅ Website works in Docker (tested on http://localhost:8000)"
else
  echo "❌ Website did not respond. Send this output to Claude."
  exit 1
fi
docker rm -f test-site > /dev/null   # free port 8000 for Jenkins

step "3/5 Starting Jenkins (first time takes 3-10 minutes)"
docker compose up -d --build

step "4/5 Waiting for Jenkins to finish starting"
for i in $(seq 1 60); do
  if docker exec jenkins test -f /var/jenkins_home/secrets/initialAdminPassword 2>/dev/null; then
    break
  fi
  sleep 5
done
PASSWORD=$(docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword 2>/dev/null || echo "not ready yet")
docker exec jenkins docker version --format '✅ Jenkins can use Docker (server {{.Server.Version}})' \
  || echo "⚠️  Jenkins cannot reach Docker: see README section 4 (Mac: 'Allow the default Docker socket')"

step "5/5 GitHub repo"
if command -v gh > /dev/null 2>&1; then
  if [ ! -d .git ]; then
    git init -b main > /dev/null
    git config user.name  > /dev/null || git config user.name  "LearnSpace Student"
    git config user.email > /dev/null || git config user.email "student@example.com"
    git add . && git commit -m "Initial commit: LearnSpace CI/CD project" > /dev/null
  fi
  gh auth status > /dev/null 2>&1 || gh auth login --web --git-protocol https
  if gh repo view learnspace > /dev/null 2>&1; then
    echo "ℹ️  Repo 'learnspace' already exists on your GitHub, not creating it again."
  else
    gh repo create learnspace --public --source=. --push
  fi
  REPO_URL="$(gh repo view learnspace --json url -q .url).git"
  echo "✅ GitHub repo: $REPO_URL"
else
  REPO_URL="https://github.com/<your-username>/learnspace.git"
  echo "ℹ️  GitHub CLI (gh) not installed. Upload the files on github.com instead (README Step 1),"
  echo "    or install it with:  brew install gh   and run this script again."
fi

echo
echo "================================================================"
echo " 🎉 DONE"
echo "  Jenkins:          http://localhost:8080"
echo "  Unlock password:  $PASSWORD"
echo "  Repository URL:   $REPO_URL"
echo
echo " Next: open Jenkins → Install suggested plugins → create admin user"
echo "       → New Item 'learnspace-pipeline' (Pipeline) → Pipeline script from SCM"
echo "       → Git → paste the Repository URL → Branch */main → Save → Build Now"
echo "  Then the website is at http://localhost:8000"
echo "================================================================"
