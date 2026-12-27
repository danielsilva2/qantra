<p align="center">
  <img src="assets/qantra-logo-oficial.svg" alt="Qantra" width="160" />
</p>

<h1 align="center">Qantra</h1>

<p align="center">
  Plataforma de gestão e execução de testes com automação e IA.<br/>
  <a href="https://qantra-app.onrender.com"><strong>qantra-app.onrender.com</strong></a>
</p>

## Sobre

A Qantra centraliza o ciclo de qualidade: projetos, casos de teste, ambientes, execuções automatizadas com evidências (screenshots, logs e resultados por passo) e apoio de IA na criação e análise de testes.

## Funcionalidades

- 🧪 Casos de teste com passos, dados e resultado esperado
- ▶️ Execuções automatizadas web (Playwright + Chromium) e de API
- 🌐 Ambientes configuráveis por projeto
- 📸 Evidências por execução: status, duração, logs e artefatos
- 🤖 Apoio de IA na geração e revisão de cenários
- 👥 Organizações, projetos e planos

## Stack

![TypeScript](https://img.shields.io/badge/TypeScript-3178C6?style=for-the-badge&logo=typescript&logoColor=white)
![Node.js](https://img.shields.io/badge/Node.js-339933?style=for-the-badge&logo=nodedotjs&logoColor=white)
![Prisma](https://img.shields.io/badge/Prisma-2D3748?style=for-the-badge&logo=prisma&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-336791?style=for-the-badge&logo=postgresql&logoColor=white)
![Redis](https://img.shields.io/badge/Redis-DC382D?style=for-the-badge&logo=redis&logoColor=white)
![BullMQ](https://img.shields.io/badge/BullMQ-E0234E?style=for-the-badge&logo=redis&logoColor=white)
![Playwright](https://img.shields.io/badge/Playwright-2EAD33?style=for-the-badge&logo=playwright&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)

- **API + Web + Worker + Runner** em um único serviço (free tier)
- **PostgreSQL** (Neon) e **Redis** (Upstash)
- Deploy contínuo no **Render** via `render.yaml` + `Dockerfile`

## Deploy

O serviço `qantra-app` roda no Render a partir deste repositório:

- `Dockerfile` (raiz) — build da aplicação e imagem final com Chromium do Playwright
- `render.yaml` — definição do serviço web (health check em `/health`)
- Variáveis obrigatórias no dashboard: `DATABASE_URL` e `REDIS_URL`

## Autor

**Daniel da Silva Nascimento** — QA, automação de testes, ISTQB.
GitHub: [@danielsilva2](https://github.com/danielsilva2) · LinkedIn: [daniel-snascimento](https://www.linkedin.com/in/daniel-snascimento/)
