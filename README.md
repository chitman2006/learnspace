# LearnSpace – Digital Learning System
**DevOps Project: Website → Docker → Jenkins CI/CD (runs fully on your laptop, ₹0 cost)**

## 1. What this project does (say this first in your viva)
LearnSpace is a simple digital learning website. A student can browse courses, filter them
by category, mark courses as finished, see a progress bar, and take a quick quiz.

The focus of the project is **automated deployment (CI/CD)**:
1. The website is packed into a **Docker image** (using the Nginx web server).
2. **Jenkins** also runs inside Docker on my laptop.
3. When I **push code to GitHub**, Jenkins notices within a minute, **tests** the code,
   builds a new image, and **deploys** it. If a test fails, the old website stays live.

```
 Me ──git push──> GitHub <──checks every minute── Jenkins (Docker container)
                                                     │ 1. Checkout
                                                     │ 2. Syntax check   ✗ stop if broken
                                                     │ 3. Build image
                                                     │ 4. Test container ✗ stop if broken
                                                     │ 5. Deploy
                                                     │ 6. Clean up
                                                     ▼
                                   Website container → http://localhost:8000
```

**Why local and not AWS?** To keep the cost at zero. The same Docker image and Jenkinsfile
would run on an AWS EC2 server without changes (see section 6).

## 2. Project files
| File | What it is |
|---|---|
| `website/index.html` | Page structure |
| `website/style.css` | Colours and layout |
| `website/script.js` | Course list, progress bar, quiz |
| `Dockerfile` | Recipe to build the website image |
| `Jenkinsfile` | The CI/CD pipeline (6 stages) |
| `docker-compose.yml` | Starts Jenkins with one command |
| `jenkins/Dockerfile` | Jenkins image with Docker CLI + Node.js + htmlhint added |
| `.dockerignore` | Files Docker should skip |

---

## 3. Step-by-step setup

You need a laptop with **8 GB RAM or more**, **15 GB free disk**, internet, and a free **GitHub** account.
Do **Part A (Mac)** or **Part B (Windows)**, then continue with the **Common steps**.

### Part A – Mac setup

**A1. Find your chip.**  Apple menu  → **About This Mac**. It says either **Apple M1/M2/M3/M4** or **Intel**.

**A2. Install Docker Desktop.**
1. Go to https://www.docker.com/products/docker-desktop/ → **Download for Mac** → pick
   **Apple Silicon** or **Intel** (from A1).
2. Open the `.dmg` → drag **Docker** into **Applications** → open Docker from Applications.
3. Accept the terms. You can skip sign-in, it isn't required.
4. Wait until the whale icon in the top menu bar stops animating and Docker Desktop shows **Engine running**.

**A3. Check Git.**  Open **Terminal** (Cmd + Space → type `Terminal` → Enter) and run:
```bash
git --version
```
If a popup asks to install **Command Line Developer Tools**, click **Install** and wait. Then run it again.

**A4. Unzip the project.**  Double-click `learnspace.zip` in Downloads. A `learnspace` folder appears. Then in Terminal:
```bash
cd ~/Downloads/learnspace
ls
```
You should see `Dockerfile  Jenkinsfile  README.md  docker-compose.yml  jenkins  website`.

> Finder hides files starting with a dot. Press **Cmd + Shift + .** to show `.dockerignore`.

Now go to the **Common steps**.

### Part B – Windows setup (Windows 10/11)

**B1. Check virtualization is on.**  Press **Ctrl + Shift + Esc** → **Performance** → **CPU**.
It should say **Virtualization: Enabled**. If it says Disabled, turn on *Intel VT-x* / *AMD SVM* in the BIOS
(search "<your laptop brand> enable virtualization BIOS").

**B2. Install WSL 2.**  Start menu → type `PowerShell` → right-click → **Run as administrator**:
```powershell
wsl --install
```
**Restart the PC** when it finishes.

**B3. Install Docker Desktop.**
1. https://www.docker.com/products/docker-desktop/ → **Download for Windows** (AMD64, or ARM64 on Snapdragon laptops).
2. Run the installer and keep **Use WSL 2 instead of Hyper-V** ticked → restart if asked.
3. Open **Docker Desktop**, accept the terms, and wait for **Engine running** (bottom-left).

**B4. Install Git.**  https://git-scm.com/download/win → run the installer → keep clicking **Next** (the defaults are fine).

**B5. Extract the project.**  Right-click `learnspace.zip` → **Extract All** → Extract.
(Don't work from inside the zip. It must be extracted.)
Open the extracted `learnspace` folder → click the address bar → type `powershell` → Enter.
A PowerShell window opens inside the folder. Check with:
```powershell
dir
```

> **Windows tip:** Don't edit `Jenkinsfile` in Notepad. Windows line endings can break the shell commands
> Jenkins runs. Make all edits on the GitHub website instead.

Now go to the **Common steps**. The commands are the same in PowerShell and the Mac Terminal.

---

### Common steps (Mac and Windows)

### Step 1 – Put the code on GitHub
1. On github.com → **+** (top right) → **New repository** → name `learnspace` → **Public** → **Create repository**.
2. Click **uploading an existing file**.
3. Open your `learnspace` folder and **select everything inside it** (the `website` and `jenkins` folders and all files).
   Drag it all onto the GitHub page. Folders upload with their structure.
4. Scroll down → **Commit changes**.
5. Check the repo shows `website/`, `jenkins/`, `Dockerfile`, `Jenkinsfile`, `docker-compose.yml` at the top level.
   If you see one `learnspace/` folder instead, you dragged the outer folder. Delete the repo and redo it.

### Step 2 – Test the website with Docker (by hand)
In Terminal or PowerShell, inside the project folder:
```bash
docker build -t learnspace .
docker run -d --name test-site -p 8000:80 learnspace
```
Open **http://localhost:8000**. The website should appear (the footer shows `Build #local`).
Remove it so Jenkins can use the port later:
```bash
docker rm -f test-site
```

### Step 3 – Start Jenkins
```bash
docker compose up -d --build
```
The first run downloads about 1 GB and takes 3–10 minutes. Check it's running:
```bash
docker ps
```
You should see a container named `jenkins`. Wait about 1 minute more for Jenkins to finish starting.

### Step 4 – Unlock Jenkins
1. Open **http://localhost:8080**
2. Get the password:
   ```bash
   docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword
   ```
3. Choose **Install suggested plugins** → create your admin user → Save and Finish.

### Step 5 – Create the pipeline
1. **New Item** → name `learnspace-pipeline` → **Pipeline** → OK
2. In the **Pipeline** section:
   - Definition: **Pipeline script from SCM**
   - SCM: **Git**
   - Repository URL: `https://github.com/<your-username>/learnspace.git`
   - Branch: `*/main`
   - Script Path: `Jenkinsfile`
3. **Save** → **Build Now** (the first build must be started by hand; after that it's automatic)
4. Click the build number → **Console Output** → `Finished: SUCCESS`
5. Open **http://localhost:8000**. The footer shows **Build #1**. 🎉

### Step 6 – Demo for the viva
**Demo A: auto deploy works.**
On GitHub, edit `website/index.html` (change the heading text) → **Commit**.
Within about 1 minute, Jenkins starts **by itself** → all stages turn green →
refresh http://localhost:8000 → the heading has changed and the footer shows the new build number.

**Demo B: a broken change is blocked.**
Edit `index.html` and delete `</h1>` → Commit → Jenkins starts → it fails at **2. Syntax check**
with *"Tag must be paired"* → refresh the website → the **old site is still running**.
Put `</h1>` back → Commit → it deploys again.

**Demo C: rollback.**
```bash
docker images learnspace                 # list all saved versions
docker rm -f learnspace-app
docker run -d --name learnspace-app -p 8000:80 --restart always learnspace:1
```
Refresh. The footer now shows Build #1.

**Show the health check:** run `docker ps`. The STATUS column shows `Up 2 minutes (healthy)`.

### Before the viva / after the viva
- Start everything: open Docker Desktop, then run `docker start jenkins learnspace-app`
- Stop everything: `docker stop jenkins learnspace-app`

---

## 4. Common errors and fixes
| Problem | Fix |
|---|---|
| `docker: command not found` / cannot connect | Open Docker Desktop and wait for "Engine running" |
| `port is already allocated` | Something is using 8000 or 8080. Run `docker ps`, then `docker rm -f <name>`, or close the other app |
| Jenkins page very slow | Docker Desktop → Settings → Resources → give it at least 4 GB RAM |
| Push doesn't start a build | Wait 1–2 minutes (polling). Make sure **Build Now** was clicked once by hand |
| **Mac:** `Cannot connect to the Docker daemon` inside Jenkins | Docker Desktop → Settings → **Advanced** → tick **Allow the default Docker socket to be used** → Apply & Restart, then `docker compose up -d --build` |
| **Windows:** `wsl --install` does nothing / Docker says WSL missing | Run `wsl --update` as administrator, restart the PC |
| **Windows:** Docker Desktop says virtualization disabled | Turn it on in BIOS (see step B1) |
| **Windows:** find what uses a port | `netstat -ano \| findstr :8080` (the last number is the process ID, which you can end in Task Manager → Details) |
| **Windows:** `$'\r': command not found` in Jenkins | A file was edited in Notepad. Fix it on the GitHub website |
| Pipeline can't find branch | Your branch may be `master`. Change `*/main` to `*/master` |
| Stage 2 fails | Console Output shows the HTML line with the error. That's the test doing its job |
| `permission denied ... docker.sock` | Run `docker compose down` then `docker compose up -d --build` (compose runs Jenkins as root) |
| Footer shows `Build #local` | You built by hand. Jenkins builds show the real number |

---

## 5. How to present your project (about 7 minutes)

Before the examiner arrives, keep these open: **Terminal/PowerShell**, **http://localhost:8000**,
**http://localhost:8080** (logged in), your **GitHub repo**, and the **Jenkinsfile** open on GitHub.

**1. Introduction (30 sec)**
"My project is **LearnSpace**, a digital learning website deployed with an automated CI/CD pipeline using
Docker and Jenkins. The website is simple on purpose. The main work is in how it's **built, tested and deployed automatically**."

**2. The problem it solves (30 sec)**
"Without CI/CD, a developer manually copies files to a server for every change. That's slow, and one mistake can
break the live website. My pipeline automates this, and it **tests the code before it reaches users**."

**3. Show the website (30 sec)**
Open localhost:8000. Click a filter, mark a course finished so the progress bar moves, answer the quiz.
Point to the footer: "This shows which Jenkins build is live."

**4. Explain the architecture (1 min)**
Draw or show the diagram from section 1:
*Developer → GitHub → Jenkins → 6 stages → Docker container → browser.*
"Jenkins itself runs in Docker. It uses my laptop's Docker through the Docker socket, so the website
container runs next to Jenkins."

**5. Walk through the 3 key files (2 min)**
- **Dockerfile**: base image Nginx, copy the website, write the build number into the page, health check.
- **docker-compose.yml**: starts Jenkins with port 8080, a volume to keep data, and the Docker socket.
- **Jenkinsfile**: read out the 6 stage names. Explain that `pollSCM` checks GitHub every minute.

**6. Live demos (2 min)**
- **Demo A (auto deploy):** change the heading on GitHub → commit → Jenkins starts by itself → refresh, and the new heading and build number appear.
- **Demo B (test blocks bad code):** delete `</h1>` → commit → it fails at Syntax check → the website still works. *This is your strongest moment.*
- **Demo C (rollback):** run an older image tag, and the footer shows the old build.
- Run `docker ps` to show **(healthy)**.

**7. Challenges I faced (30 sec)** (examiners love this, so say what really happened to you; common ones are)
- "GitHub webhooks can't reach `localhost`, so I used **polling** instead."
- "Jenkins in a container couldn't run Docker, so I **mounted the Docker socket** and added the Docker CLI to the Jenkins image."
- "Port conflicts. I mapped the website to **8000** and Jenkins to **8080**."

**8. What I learned + future scope (30 sec)**
"I learned containerisation, Pipeline as Code, automated testing and rollback. Next, I'd deploy it on
**AWS EC2** with a webhook, push images to **ECR**, add HTTPS and a database."

> **Backup plan:** take screenshots tonight of a green pipeline, a failed pipeline (Demo B), the website,
> and `docker ps`. If Wi-Fi or the laptop fails in the viva, show the screenshots.

---

## 6. Night-before & morning checklist
**Tonight**
- [ ] Full setup done, Build #1 green
- [ ] Practised Demo A, B and C at least once each
- [ ] Screenshots taken (backup)
- [ ] Read the viva Q&A in section 7 twice

**Morning of the viva**
- [ ] Laptop charged + charger packed
- [ ] Open Docker Desktop → wait for **Engine running**
- [ ] `docker start jenkins learnspace-app`
- [ ] Open localhost:8000 and localhost:8080 (log in)
- [ ] Logged in to GitHub in the browser
- [ ] Wi-Fi/hotspot works (Jenkins needs internet to reach GitHub)
- [ ] Make sure the site is working (Demo B left `</h1>` fixed)

---

## 7. Viva questions & answers

### Docker
**Q: What is Docker?**
A tool that packages an application with everything it needs into a *container*, so it runs the same on any machine.

**Q: Image vs container?**
An image is the recipe or template, and it is read-only. A container is a running copy of an image.

**Q: Docker vs Virtual Machine?**
A VM runs a full operating system, so it's heavy. Containers share the host's kernel, so they're light and start in seconds.

**Q: Explain your Dockerfile.**
`FROM nginx:alpine` uses a small web server image. `COPY` puts my website into Nginx's folder.
`RUN sed ...` writes the build number into the footer. `HEALTHCHECK` checks the site every 30 seconds.
`EXPOSE 80` documents the port.

**Q: Why Nginx?**
It's a fast, lightweight web server, ideal for static HTML, CSS and JS files.

**Q: What does `-p 8000:80` mean?**
Port mapping: port 8000 on my laptop (left) goes to port 80 inside the container (right).

**Q: What is Docker Compose?**
A tool that starts containers from a YAML file, so I can start Jenkins with one command
instead of a long `docker run` with many options.

**Q: What is a volume?**
Storage that lives outside the container. `jenkins_home` keeps my Jenkins jobs and settings even if the container is deleted.

**Q: What is a HEALTHCHECK?**
A command Docker runs regularly inside the container. Mine requests the homepage with `wget`.
If it fails 3 times in a row, Docker marks the container as **unhealthy**.

### Jenkins / CI-CD
**Q: What is Jenkins?**
An open-source automation server used for CI/CD.

**Q: What is CI/CD?**
Continuous Integration / Continuous Deployment. It means automatically testing, building and
deploying code every time it changes.

**Q: What is a Jenkinsfile?**
The pipeline written as code, stored in the same Git repo as the app ("Pipeline as Code").

**Q: How does Jenkins know you pushed code?**
**Poll SCM.** Jenkins checks GitHub every minute, and if there's a new commit, it runs the pipeline.

**Q: Why polling and not a webhook?**
With a webhook, GitHub sends a message to Jenkins. That needs Jenkins to be reachable from the internet,
but mine runs on `localhost`. Polling works because Jenkins reaches out to GitHub instead.
On a cloud server I would use a webhook.

**Q: Explain your pipeline stages.**
Checkout → Syntax check → Build image → Test container → Deploy → Clean up.

**Q: What tests does your pipeline run?**
(1) A **syntax check**: htmlhint validates the HTML, and `node --check` validates the JavaScript.
(2) A **smoke test**: it starts the new image as a test container and checks the page loads and shows the correct build number.

**Q: What happens if a test fails?**
The pipeline stops, the Deploy stage never runs, and the old working website stays live.
Bad code never reaches users.

**Q: What is a smoke test?**
A quick basic test that checks the app starts and responds. It doesn't test every feature.

**Q: How does Jenkins run Docker commands when Jenkins itself is in a container?**
I mount my laptop's Docker socket (`/var/run/docker.sock`) into the Jenkins container and add the
Docker CLI to the Jenkins image. So Jenkins controls my laptop's Docker. The website containers run
next to Jenkins, not inside it.

**Q: Why `|| true` in some commands?**
On the first run there's no old container to remove, so `docker rm` would fail. `|| true` ignores that error.

**Q: How does the build number get onto the website?**
Jenkins has a built-in variable `BUILD_NUMBER`. I pass it to Docker with `--build-arg`, and `sed`
writes it into the footer.

**Q: Why tag images with the build number?**
So every version is kept. That makes **rollback** easy: I just run an older tag.

**Q: What is rollback?**
Going back to a previous working version when a new release has a problem.

**Q: What does `--restart always` do?**
If the container crashes or the laptop restarts Docker, the website starts again automatically.

### Cloud (from your training)
**Q: How would you move this to AWS?**
Launch an EC2 instance, install Docker, copy the project, and run `docker compose up -d --build`.
Open ports 8080 and 8000 in the Security Group, and replace polling with a GitHub webhook. Nothing in the code changes.

**Q: What is EC2?**
Elastic Compute Cloud, the AWS service that gives you virtual servers.

**Q: What is a Security Group?**
A virtual firewall for EC2 that controls which ports are open.

**Q: Future improvements?**
Deploy on AWS EC2, push images to Docker Hub or AWS ECR, use a GitHub webhook, add HTTPS,
add a database and user login, add email alerts on failed builds, and use Kubernetes for scaling.

---

## 8. (Later) Moving to AWS EC2
When you have credits or the free tier: launch an Ubuntu EC2 (t3.small or bigger), open ports 22, 8000 and 8080,
then run:
```bash
sudo apt update && sudo apt install -y docker.io docker-compose-v2 git
sudo usermod -aG docker ubuntu && newgrp docker
git clone https://github.com/<your-username>/learnspace.git && cd learnspace
docker compose up -d --build
```
Then follow Steps 4–6 using `http://<EC2-IP>:8080` instead of localhost.
