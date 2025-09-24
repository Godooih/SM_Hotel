# 🏨 S\&M Hotel - Aplicativo de Planejamento de Viagens

Aplicativo **Flutter** desenvolvido para a empresa **S\&M Desenvolvimento Mobile**.
O objetivo do **S\&M Hotel** é auxiliar os usuários no planejamento de suas viagens, permitindo:

  - Visualizar destinos turísticos
  - Calcular custos de hospedagem
  - Simular e revisar uma reserva

-----

## ✨ Funcionalidades

### 🔑 Autenticação de Usuário

  - Tela de Login consumindo uma **API local (`json-server`)**.
  - Tela de Cadastro de novos usuários com requisição **`POST`**.

### 🌍 Listagem de Destinos

  - Visualização de **10 destinos** (nacionais e internacionais).
  - Cada destino exibe:
      - Imagem
      - Nome
      - Valor da diária
      - Valor por acompanhante
  - Imagens carregadas a partir de **assets locais**.

### 💰 Cálculo de Viagem

  - Botões para adicionar número de diárias e acompanhantes.
  - Cálculo do **valor total da viagem**.
  - Opção de pagamento via **PIX** com **10% de desconto**.

### 📋 Checkout

  - Tela de resumo para revisar detalhes antes de confirmar a reserva.

### 📦 Gerenciamento de Estado

  - Uso do pacote **`provider`** para gerenciar:
      - Carrinho de compras
      - Detalhes do checkout

-----

## 🛠️ Pré-requisitos

Antes de começar, instale em sua máquina:

  - [Flutter SDK](https://docs.flutter.dev/get-started/install)
  - [Node.js e npm](https://nodejs.org/) (para rodar o `json-server`)

-----

## 🚀 Como Executar o Projeto

Siga os passos abaixo para configurar e rodar o ambiente de desenvolvimento.

### 1\. Configuração do Backend (JSON Server)

**a. Instale o JSON Server**

```bash
npm install -g json-server
```

**b. Inicie o servidor**

No terminal, navegue até a pasta raiz do projeto (onde está o `db.json`) e execute:

```bash
json-server --watch db.json
```

> ℹ️ O servidor estará rodando em `http://localhost:3000`. Mantenha este terminal aberto enquanto usa o app.

### 2\. Configuração do App Flutter

**a. Clone o projeto**

```bash
git clone <url-do-repositorio>
cd <nome-do-repositorio>
```

**b. Crie a pasta de imagens**

Na raiz do projeto, certifique-se de que a estrutura de pastas exista:

```
/assets
  /images
```

Adicione as imagens dos destinos (ex: `angra_dos_reis.jpg`, `paris.jpg`, etc.) dentro de `assets/images/`.

**c. Instale as dependências**

```bash
flutter pub get
```

**d. Ajuste o IP da API (se necessário)**

No arquivo `lib/main.dart`, altere a URL da API conforme o ambiente:

  - **Web (Chrome):** `http://localhost:3000`
  - **Emulador Android:** `http://10.0.2.2:3000`
  - **Dispositivo Físico:** IP da sua máquina na rede (ex: `http://192.168.1.10:3000`)

**e. Execute o aplicativo**

```bash
flutter run
```

Selecione o dispositivo desejado (Chrome, Android ou iOS) quando solicitado.

-----

## 📂 Estrutura do Projeto

```
.
├── assets
│   └── images/         # Imagens dos destinos de viagem
├── lib
│   └── main.dart       # Arquivo principal com lógica e telas
├── db.json             # Banco de dados simulado do json-server
└── pubspec.yaml        # Dependências (provider, http) e assets
```

-----

## 👨‍💻 Tecnologias Utilizadas

  - **Flutter**
  - **Provider** (Gerenciamento de estado)
  - **JSON Server** (Simulação de API REST)
  - **HTTP Package**

-----

## 📌 Observações

**Este projeto tem fins educacionais e foi desenvolvido como parte do portfólio da empresa S\&M Desenvolvimento Mobile.**