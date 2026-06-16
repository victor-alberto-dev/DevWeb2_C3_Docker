# 🐳 DevWeb2 — CRUD com Docker

**API REST de produtos containerizada com Node.js, Prisma e SQLite**

![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![Node.js](https://img.shields.io/badge/Node.js-339933?style=for-the-badge&logo=nodedotjs&logoColor=white)
![Prisma](https://img.shields.io/badge/Prisma-2D3748?style=for-the-badge&logo=prisma&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-003B57?style=for-the-badge&logo=sqlite&logoColor=white)

---

## 📦 Sobre o projeto

CRUD de produtos rodando 100% em Docker. O foco é demonstrar o uso de **Dockerfile** e **docker-compose** para containerizar uma aplicação Node.js com banco de dados SQLite embutido via Prisma ORM.

## 🗂️ Estrutura

```
DevWeb2_C3_Docker/
├── backend/
│   ├── src/
│   │   └── index.js        # API Express com as rotas CRUD
│   ├── prisma/
│   │   └── schema.prisma   # Model do banco de dados
│   ├── Dockerfile          # Receita para construir a imagem
│   └── package.json
├── data/                   # Banco SQLite persistido fora do container (NÃO vem no clone — criada automaticamente pelo Docker na primeira execução)
├── api.sh                  # Script interativo para testar a API
├── .gitignore               # Ignora node_modules/ e data/
└── docker-compose.yml      # Orquestração dos containers
```

> **Nota:** as pastas `backend/node_modules/` e `data/` não são versionadas
> (estão no `.gitignore`). `node_modules` é reinstalado pelo próprio Dockerfile
> durante o build, e `data/` é criada automaticamente quando o container sobe.

## 🐋 Como o Docker está configurado

### `Dockerfile`

```dockerfile
FROM node:20-alpine                  # imagem base leve (~50MB)
RUN apk add --no-cache openssl       # dependência do Prisma no Alpine
WORKDIR /app
COPY package.json ./                 # copia só o package.json primeiro...
RUN npm install                      # ...para o Docker cachear as dependências
COPY . .                             # só depois copia o restante do código
RUN npx prisma generate              # gera o Prisma Client
EXPOSE 3000
CMD ["sh", "-c", "npx prisma db push && node src/index.js"]
# db push roda toda vez que o container inicia, garantindo que o banco existe
```

> **Por que copiar o `package.json` separado?**
> O Docker constrói a imagem em camadas. Se as dependências não mudaram,
> ele reutiliza o cache do `npm install` e o rebuild fica muito mais rápido.

### `docker-compose.yml`

```yaml
services:
  backend:
    build: ./backend         # constrói a imagem a partir do Dockerfile
    ports:
      - "3000:3000"          # mapeia porta do host → container
    volumes:
      - ./data:/app/prisma/data  # persiste o banco SQLite fora do container
```

> **Por que o volume aponta para `prisma/data` e não para `prisma/`?**
> Se mapeássemos a pasta `prisma/` inteira, o Docker sobrescreveria o
> `schema.prisma` com uma pasta vazia e o Prisma não encontraria o schema.
> Mapeando só a subpasta `data/`, o arquivo de banco persiste sem afetar o schema.

## 🚀 Como rodar

```bash
# Clonar o repositório
git clone https://github.com/victor-alberto-dev/DevWeb2_C3_Docker.git
cd DevWeb2_C3_Docker

# Instalar dependências (necessário para gerar o package-lock.json)
cd backend && npm install && cd ..

# Subir o container
docker-compose up --build
```

A API estará disponível em **http://localhost:3000**

## 🛣️ Endpoints

| Método   | Rota             | Ação              |
|----------|------------------|-------------------|
| `GET`    | `/produtos`      | Listar todos      |
| `GET`    | `/produtos/:id`  | Buscar por ID     |
| `POST`   | `/produtos`      | Criar produto     |
| `PUT`    | `/produtos/:id`  | Atualizar produto |
| `DELETE` | `/produtos/:id`  | Deletar produto   |

## 🧪 Testando com o script interativo

```bash
bash api.sh
```

```
=========================
   API de Produtos 🐳
=========================
1) Criar produto
2) Listar todos
3) Buscar por ID
4) Atualizar produto
5) Deletar produto
0) Sair
=========================
```

## ☁️ Demonstração em VM Azure

Este projeto também foi testado em uma VM Ubuntu 24.04 (Standard B2s) no Azure,
com Docker instalado via `get.docker.com` e a porta 3000 liberada no NSG.
Após o `git clone` na VM, bastou rodar `docker compose up --build` (sem hífen,
plugin novo do Docker) e a API ficou acessível externamente pelo IP público.

## 🔧 Comandos úteis

```bash
docker-compose up           # sobe sem rebuild
docker-compose up --build   # sobe com rebuild da imagem
docker-compose down         # derruba os containers
docker ps                   # lista containers rodando
docker logs crud_backend    # ver logs do container
```