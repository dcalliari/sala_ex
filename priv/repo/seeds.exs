# Script para popular o banco de dados com dados de exemplo

alias SalaChat.{Accounts, Classes, Lessons, Messages, Repo}

# Limpar dados existentes (apenas em desenvolvimento)
if Mix.env() == :dev do
  Repo.delete_all(Messages.Attachment)
  Repo.delete_all(Messages.ChatMessage)
  Repo.delete_all(Lessons.Lesson)
  Repo.delete_all(Classes.Class)
  Repo.delete_all(Accounts.User)
end

# Criar usuários
{:ok, prof_joao} = Accounts.create_user(%{
  name: "Prof. João Silva",
  email: "joao.silva@universidade.edu",
  role: :professor
})

{:ok, prof_maria} = Accounts.create_user(%{
  name: "Prof. Maria Santos",
  email: "maria.santos@universidade.edu",
  role: :professor
})

{:ok, aluno_pedro} = Accounts.create_user(%{
  name: "Pedro Oliveira",
  email: "pedro.oliveira@aluno.edu",
  role: :aluno
})

{:ok, aluna_ana} = Accounts.create_user(%{
  name: "Ana Costa",
  email: "ana.costa@aluno.edu",
  role: :aluno
})

{:ok, aluno_carlos} = Accounts.create_user(%{
  name: "Carlos Ferreira",
  role: :aluno
})

# Criar turmas
{:ok, comp101} = Classes.create_class(%{
  name: "Comp 101",
  description: "Introdução à Ciência da Computação"
})

{:ok, prog201} = Classes.create_class(%{
  name: "Prog 201",
  description: "Programação Orientada a Objetos"
})

{:ok, web301} = Classes.create_class(%{
  name: "Web 301",
  description: "Desenvolvimento Web Avançado"
})

# Criar aulas
now = DateTime.utc_now()
one_hour_ago = DateTime.add(now, -3600, :second)
two_hours_later = DateTime.add(now, 7200, :second)
tomorrow = DateTime.add(now, 86400, :second)

# Aula ativa no momento (para demonstração)
{:ok, aula_ativa} = Lessons.create_lesson(%{
  title: "Introdução aos Algoritmos",
  start_time: one_hour_ago,
  end_time: two_hours_later,
  class_id: comp101.id
})

# Aula futura
{:ok, aula_futura} = Lessons.create_lesson(%{
  title: "Estruturas de Dados",
  start_time: tomorrow,
  end_time: DateTime.add(tomorrow, 3600, :second),
  class_id: comp101.id
})

# Aula de programação
{:ok, aula_prog} = Lessons.create_lesson(%{
  title: "Classes e Objetos",
  start_time: DateTime.add(now, 1800, :second),  # em 30 minutos
  end_time: DateTime.add(now, 5400, :second),     # termina em 1h30
  class_id: prog201.id
})

# Aula de web
{:ok, aula_web} = Lessons.create_lesson(%{
  title: "APIs REST com Phoenix",
  start_time: DateTime.add(now, -1800, :second),  # começou há 30 min
  end_time: DateTime.add(now, 1800, :second),     # termina em 30 min
  class_id: web301.id
})

# Criar algumas mensagens na aula ativa
{:ok, _msg1} = Messages.create_message(%{
  content: "Bem-vindos à aula de algoritmos!",
  lesson_id: aula_ativa.id,
  user_id: prof_joao.id
})

{:ok, _msg2} = Messages.create_message(%{
  content: "Professor, poderia explicar novamente o conceito de recursão?",
  lesson_id: aula_ativa.id,
  user_id: aluno_pedro.id
})

{:ok, _msg3} = Messages.create_message(%{
  content: "Claro! Recursão é quando uma função chama a si mesma...",
  lesson_id: aula_ativa.id,
  user_id: prof_joao.id
})

{:ok, _msg4} = Messages.create_message(%{
  content: "Muito obrigada pela explicação!",
  lesson_id: aula_ativa.id,
  user_id: aluna_ana.id
})

# Mensagens na aula de web
{:ok, _msg5} = Messages.create_message(%{
  content: "Hoje vamos aprender sobre APIs REST",
  lesson_id: aula_web.id,
  user_id: prof_maria.id
})

{:ok, _msg6} = Messages.create_message(%{
  content: "Vamos usar o Phoenix Framework",
  lesson_id: aula_web.id,
  user_id: prof_maria.id
})

IO.puts("Seeds executados com sucesso!")

IO.puts("\n=== INFORMAÇÕES PARA TESTE ===")
IO.puts("Aula Ativa (Comp 101):")
IO.puts("  ID: #{aula_ativa.id}")
IO.puts("  Código de Acesso: #{aula_ativa.access_code}")
IO.puts("  Status: Ativa")

IO.puts("\nAula Web (Web 301):")
IO.puts("  ID: #{aula_web.id}")
IO.puts("  Código de Acesso: #{aula_web.access_code}")
IO.puts("  Status: Ativa")

IO.puts("\nAula Programação (Prog 201):")
IO.puts("  ID: #{aula_prog.id}")
IO.puts("  Código de Acesso: #{aula_prog.access_code}")
IO.puts("  Status: Inicia em 30 minutos")

IO.puts("\n=== EXEMPLOS DE TESTE ===")
IO.puts("1. Validar acesso à aula:")
IO.puts("   POST /api/lessons/validate")
IO.puts("   Body: {\"access_code\": \"#{aula_ativa.access_code}\"}")

IO.puts("\n2. Conectar ao WebSocket:")
IO.puts("   ws://localhost:4000/socket/websocket")
IO.puts("   Channel: lesson:#{aula_ativa.id}")
IO.puts("   Payload: {\"access_code\": \"#{aula_ativa.access_code}\", \"user\": {\"name\": \"Teste\", \"role\": \"aluno\"}}")

IO.puts("\n3. Listar mensagens:")
IO.puts("   GET /api/lessons/#{aula_ativa.id}/messages")

IO.puts("\n4. QR Code:")
IO.puts("   GET /api/lessons/#{aula_ativa.id}/qr-code")
