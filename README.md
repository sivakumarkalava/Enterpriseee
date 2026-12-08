# Enterpriseee


# DevOps / Platform Engineer Take-Home Assignment

## Repository Layout

```text
.
├── setup.sh            # Idempotent end-to-end setup for kind, ingress-nginx, and Helm release
├── README.md           # Documentation, resource sizing, trade-offs, and AI disclosure
├── ANSWERS.md          # dont know how to do this.
├── service/            # Python HTTP service (/ and /healthz), multi-stage Dockerfile, .dockerignore
├── chart/              # Helm chart (Deployment, Service, Ingress, ConfigMap)
└── lab/                # Part 4 debugging lab (broken-chart/, FINDINGS.md, session recording)///but cannot do this because run out of time because WSL took much time to install, always catastrophic failures, but somehow                               installed it, and also this version of implementing is very new to me, i always preferred to work on ec2, installing jenkins docker kubernetes on ec2 instance itself, i never had a chance to work                              on local
How i used AI?
1. I used claude to understand the Assignment.md file with all the instructions and which part has which tasks, where to start and i explained my approch and followed the process.
2. Used Gemini to write python code and docker file, yaml files as well.
3. In this process i faced many issues everything troubleshooted with help of gemini.
4. Coming to setup.sh, i used git bash to run the yaml files, but all pod, svc, ingress, configmap yaml files are written with help of Gemini.
5. I understand that i created a local cluster and the pods, svc, ingress and configMaps. but somehow ingress was not created the way that i wanted, later corrected.
6. Stopped with part 3, because of time limits, but i have a process to troubleshoot broken envionment.
7. Firstly i will verify all the all the backups are present, verify each service status and what was the error thrown.
8. Fetch all the error logs, traces, describing events, and follow the troubleshooting steps.
9. One thing to mention is that, i have handson on doing projects in cloud so i cannot expose my handson here, but if i get a chance again i will develop end to end in cloud and explain the process that i did.
