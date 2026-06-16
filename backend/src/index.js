const express = require("express");
const { PrismaClient } = require("@prisma/client");

const app = express();
const prisma = new PrismaClient();

app.use(express.json());

app.get("/produtos", async (req, res) => {
  const produtos = await prisma.produto.findMany();
  res.json(produtos);
});

app.get("/produtos/:id", async (req, res) => {
  const produto = await prisma.produto.findUnique({
    where: { id: Number(req.params.id) },
  });
  if (!produto) return res.status(404).json({ erro: "Produto não encontrado" });
  res.json(produto);
});

app.post("/produtos", async (req, res) => {
  const { nome, preco, estoque } = req.body;
  const produto = await prisma.produto.create({
    data: { nome, preco, estoque },
  });
  res.status(201).json(produto);
});

app.put("/produtos/:id", async (req, res) => {
  const { nome, preco, estoque } = req.body;
  const produto = await prisma.produto.update({
    where: { id: Number(req.params.id) },
    data: { nome, preco, estoque },
  });
  res.json(produto);
});

app.delete("/produtos/:id", async (req, res) => {
  try {
    await prisma.produto.delete({
      where: { id: Number(req.params.id) },
    });
    res.status(204).send();
  } catch (e) {
    res.status(404).json({ erro: "Produto não encontrado" });
  }
});

app.get("/", (req, res) => {
  res.json({ status: "API rodando!" });
});

app.listen(3000, () => {
  console.log("Servidor rodando na porta 3000");
});