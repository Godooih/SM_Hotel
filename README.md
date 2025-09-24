# 🏨 S&M Hotel - Aplicativo de Planejamento de Viagens

Aplicativo **Flutter** desenvolvido para a empresa **S&M Desenvolvimento Mobile**.  
O objetivo do **S&M Hotel** é auxiliar os usuários no planejamento de suas viagens, permitindo:

- Visualizar destinos turísticos  
- Calcular custos de hospedagem  
- Simular e revisar uma reserva  

---

## ✨ Funcionalidades

### 🔑 Autenticação de Usuário
- Tela de Login consumindo uma **API local (json-server)**  
- Tela de Cadastro de novos usuários com requisição **POST**

### 🌍 Listagem de Destinos
- Visualização de **10 destinos** (nacionais e internacionais)  
- Cada destino exibe:
  - Imagem  
  - Nome  
  - Valor da diária  
  - Valor por acompanhante  
- Imagens carregadas a partir de **assets locais**

### 💰 Cálculo de Viagem
- Botões para adicionar número de diárias e acompanhantes  
- Cálculo do **valor total da viagem**  
- Opção de pagamento via **PIX** com **10% de desconto**

### 📋 Checkout
- Tela de resumo para revisar detalhes antes de confirmar a reserva  

### 📦 Gerenciamento de Estado
- Uso do pacote **provider** para gerenciar:
  - Carrinho de compras  
  - Detalhes do checkout  

---

## 🛠 Pré-requisitos

Antes de começar, instale em sua máquina:

- [Flutter SDK](https://docs.flutter.dev/get-started/install)  
- [Node.js e npm](https://nodejs.org/) (para rodar o `json-server`)  

---

## 🚀 Como Executar o Projeto

### 1. Configuração do Backend (JSON Server)

**a. Instale o JSON Server**  
```bash
npm install -g json-server
```
**b. Inicie o servidor**
No terminal, navegue até a pasta raiz do projeto (onde está o db.json) e execute:
```bash
json-server --watch db.json
```