# SalaChat

Um sistema de chat em tempo real para salas de aula, construído com Phoenix/Elixir. Permite que professores criem aulas com códigos de acesso únicos e estudantes participem de conversas durante o período da aula.

## 🚀 Funcionalidades

### 👥 Gerenciamento de Usuários
- **Professores**: Podem criar e gerenciar aulas e turmas
- **Alunos**: Podem participar de aulas através de códigos de acesso
- Sistema de roles (professor/aluno)

### 📚 Gerenciamento de Turmas e Aulas
- Criação e gerenciamento de turmas
- Agendamento de aulas com horários específicos
- Geração automática de códigos de acesso únicos
- QR Code para acesso rápido às aulas
- Controle de aulas ativas baseado em horário

### 💬 Sistema de Chat
- Chat em tempo real durante as aulas
- Mensagens organizadas por aula
- Sistema de anexos (imagens, PDFs, etc.)
- Busca e filtros de mensagens
- Paginação de mensagens

### 🔐 Controle de Acesso
- Acesso às aulas via código único
- Validação de horário das aulas
- QR Code para facilitar o acesso

## 🛠️ Tecnologias Utilizadas

- **Elixir** ~> 1.14
- **Phoenix Framework** ~> 1.7.21
- **Ecto/PostgreSQL** para persistência de dados
- **Bandit** como servidor HTTP
- **UUID** para IDs únicos
- **QR Code** para geração de códigos QR
- **AWS S3** (ex_aws/ex_aws_s3) para storage de arquivos
- **CORS Plug** para suporte a CORS

## 📋 Pré-requisitos

- Elixir 1.14 ou superior
- Erlang/OTP 25 ou superior
- PostgreSQL 12 ou superior
- Node.js (para assets se necessário)

## 🔧 Instalação

1. **Clone o repositório**
   ```bash
   git clone <repository-url>
   cd sala_chat
   ```

2. **Instale as dependências**
   ```bash
   mix deps.get
   ```

3. **Configure o banco de dados**
   ```bash
   # Edite config/dev.exs com suas credenciais do PostgreSQL
   mix ecto.create
   mix ecto.migrate
   ```

4. **Popule o banco com dados iniciais (opcional)**
   ```bash
   mix run priv/repo/seeds.exs
   ```

5. **Execute o servidor**
   ```bash
   mix phx.server
   ```

6. **Acesse a aplicação**
   - API disponível em: `http://localhost:4000/api`

## 🗄️ Estrutura do Banco de Dados

### Principais Entidades

- **Users**: Usuários do sistema (professores e alunos)
- **Classes**: Turmas/disciplinas
- **Lessons**: Aulas com horários e códigos de acesso
- **ChatMessages**: Mensagens do chat
- **Attachments**: Arquivos anexados às mensagens

## 🌐 API Endpoints

### Usuários
```
GET    /api/users              # Lista usuários
POST   /api/users              # Cria usuário
GET    /api/users/:id          # Busca usuário
PUT    /api/users/:id          # Atualiza usuário
DELETE /api/users/:id          # Remove usuário
GET    /api/users/role/:role   # Lista por role (professor/aluno)
```

### Turmas
```
GET    /api/classes            # Lista turmas
POST   /api/classes            # Cria turma
GET    /api/classes/:id        # Busca turma
PUT    /api/classes/:id        # Atualiza turma
DELETE /api/classes/:id        # Remove turma
```

### Aulas
```
GET    /api/lessons                    # Lista aulas
POST   /api/lessons                    # Cria aula
GET    /api/lessons/:id                # Busca aula
PUT    /api/lessons/:id                # Atualiza aula
DELETE /api/lessons/:id                # Remove aula
POST   /api/lessons/validate           # Valida código de acesso
GET    /api/lessons-active             # Lista aulas ativas
GET    /api/lessons/:id/qr-code        # Gera QR Code da aula
```

### Mensagens
```
GET    /api/lessons/:lesson_id/messages         # Lista mensagens da aula
POST   /api/lessons/:lesson_id/messages         # Cria mensagem
GET    /api/lessons/:lesson_id/messages/:id     # Busca mensagem
DELETE /api/lessons/:lesson_id/messages/:id     # Remove mensagem
GET    /api/lessons/:lesson_id/messages/search  # Busca mensagens
POST   /api/lessons/:lesson_id/messages/upload  # Upload com arquivos
```

## 🔑 Códigos de Acesso

Cada aula possui um código único de 8 caracteres gerado automaticamente. Os alunos podem:

1. **Inserir o código manualmente** no endpoint `/api/lessons/validate`
2. **Escanear o QR Code** gerado pelo endpoint `/api/lessons/:id/qr-code`

### Validação de Acesso
- O código deve existir e pertencer a uma aula válida
- A aula deve estar no horário ativo (entre `start_time` e `end_time`)
- Retorna erro se a aula não estiver ativa ou código inválido

## 📎 Sistema de Anexos

### Tipos de Arquivo Suportados
- Imagens: JPG, JPEG, PNG, GIF
- Documentos: PDF
- Outros formatos como `application/octet-stream`

### Upload de Arquivos
```bash
POST /api/lessons/:lesson_id/messages/upload
Content-Type: multipart/form-data

{
  "content": "Mensagem com anexo",
  "user_id": "uuid",
  "files": [arquivo1, arquivo2]
}
```

## ⚙️ Configuração

### Variáveis de Ambiente

```bash
# Banco de dados
DATABASE_URL=postgresql://user:pass@localhost/sala_chat_dev

# AWS S3 (opcional)
AWS_ACCESS_KEY_ID=your_access_key
AWS_SECRET_ACCESS_KEY=your_secret_key
AWS_REGION=us-east-1
S3_BUCKET=your-bucket-name

# Servidor
PORT=4000
PHX_HOST=localhost
```

### Configuração do Banco
Edite `config/dev.exs`:

```elixir
config :sala_chat, SalaChat.Repo,
  username: "seu_usuario",
  password: "sua_senha",
  hostname: "localhost",
  database: "sala_chat_dev",
  show_sensitive_data_on_connection_error: true,
  pool_size: 10
```

## 🧪 Testes

```bash
# Executar todos os testes
mix test

# Executar com coverage
mix test --cover

# Executar testes específicos
mix test test/sala_chat/lessons_test.exs
```

## 📝 Exemplos de Uso

### 1. Criar uma aula
```bash
curl -X POST http://localhost:4000/api/lessons \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Matemática - Álgebra Linear",
    "start_time": "2024-03-15T10:00:00Z",
    "end_time": "2024-03-15T11:30:00Z",
    "class_id": "class-uuid"
  }'
```

### 2. Validar acesso à aula
```bash
curl -X POST http://localhost:4000/api/lessons/validate \
  -H "Content-Type: application/json" \
  -d '{"access_code": "ABC12345"}'
```

### 3. Enviar mensagem
```bash
curl -X POST http://localhost:4000/api/lessons/lesson-uuid/messages \
  -H "Content-Type: application/json" \
  -d '{
    "content": "Olá turma!",
    "user_id": "user-uuid"
  }'
```

## 🏗️ Arquitetura

O projeto segue os padrões do Phoenix Framework:

```
lib/
├── sala_chat/           # Contextos de negócio
│   ├── accounts/        # Gerenciamento de usuários
│   ├── classes/         # Gerenciamento de turmas
│   ├── lessons/         # Gerenciamento de aulas
│   └── messages/        # Sistema de mensagens
├── sala_chat_web/       # Interface web (controllers, etc.)
│   ├── controllers/     # Controladores da API
│   └── channels/        # WebSockets (se implementado)
└── sala_chat.ex         # Módulo principal
```

## 🔒 Segurança

- Validação de dados em todos os endpoints
- Controle de acesso baseado em horários
- Sanitização de uploads de arquivos
- Códigos de acesso únicos e temporários

## 🚀 Deploy

### Usando Docker (Recomendado)

1. **Criar Dockerfile**
2. **Build da imagem**
3. **Deploy em produção**

### Deploy Manual

1. **Configurar variáveis de produção**
2. **Executar migrações**
3. **Compilar release**
4. **Iniciar aplicação**

## 🤝 Contribuição

1. Fork o projeto
2. Crie uma feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit suas mudanças (`git commit -m 'Add some AmazingFeature'`)
4. Push para a branch (`git push origin feature/AmazingFeature`)
5. Abra um Pull Request

## 📄 Licença

Este projeto está sob licença MIT. Veja o arquivo `LICENSE` para mais detalhes.

## 📞 Suporte

Para dúvidas ou suporte:
- Abra uma issue no GitHub
- Contate a equipe de desenvolvimento

---

**SalaChat** - Conectando professores e alunos em tempo real! 🎓💬
