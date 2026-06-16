#!/bin/bash

BASE_URL="http://localhost:3000"

criar_produto() {
  echo ""
  read -p "Nome: " nome
  read -p "Preço: " preco
  read -p "Estoque: " estoque

  curl -s -X POST "$BASE_URL/produtos" \
    -H "Content-Type: application/json" \
    -d "{\"nome\": \"$nome\", \"preco\": $preco, \"estoque\": $estoque}" | cat
  echo ""
}

listar_produtos() {
  echo ""
  curl -s "$BASE_URL/produtos" | cat
  echo ""
}

buscar_produto() {
  echo ""
  read -p "ID do produto: " id
  curl -s "$BASE_URL/produtos/$id" | cat
  echo ""
}

atualizar_produto() {
  echo ""
  read -p "ID do produto: " id
  read -p "Novo nome: " nome
  read -p "Novo preço: " preco
  read -p "Novo estoque: " estoque

  curl -s -X PUT "$BASE_URL/produtos/$id" \
    -H "Content-Type: application/json" \
    -d "{\"nome\": \"$nome\", \"preco\": $preco, \"estoque\": $estoque}" | cat
  echo ""
}

deletar_produto() {
  echo ""
  read -p "ID do produto: " id
  resposta=$(curl -s -X DELETE "$BASE_URL/produtos/$id" -w "%{http_code}" -o /dev/null)

  if [ "$resposta" -eq 204 ]; then
    echo "Produto $id deletado."
  else
    echo "Produto $id não encontrado."
  fi
  echo ""
}

while true; do
  echo "========================="
  echo "   API de Produtos 🐳"
  echo "========================="
  echo "1) Criar produto"
  echo "2) Listar todos"
  echo "3) Buscar por ID"
  echo "4) Atualizar produto"
  echo "5) Deletar produto"
  echo "0) Sair"
  echo "========================="
  read -p "Escolha: " opcao

  case $opcao in
    1) criar_produto ;;
    2) listar_produtos ;;
    3) buscar_produto ;;
    4) atualizar_produto ;;
    5) deletar_produto ;;
    0) echo "Saindo..."; exit 0 ;;
    *) echo "Opção inválida." ;;
  esac
done