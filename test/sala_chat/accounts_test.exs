defmodule SalaChat.AccountsTest do
  use SalaChat.DataCase

  alias SalaChat.Accounts

  describe "users" do
    alias SalaChat.Accounts.User

    import SalaChat.AccountsFixtures

    @invalid_attrs %{name: nil, role: nil}

    test "list_users/0 returns all users" do
      user = user_fixture()
      assert Accounts.list_users() == [user]
    end

    test "get_user/1 returns the user with given id" do
      user = user_fixture()
      assert {:ok, returned_user} = Accounts.get_user(user.id)
      assert returned_user.id == user.id
    end

    test "create_user/1 with valid data creates a user" do
      valid_attrs = %{name: "some name", role: :aluno, email: "test@example.com"}

      assert {:ok, %User{} = user} = Accounts.create_user(valid_attrs)
      assert user.name == "some name"
      assert user.role == :aluno
      assert user.email == "test@example.com"
    end

    test "create_user/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Accounts.create_user(@invalid_attrs)
    end

    test "list_users_by_role/1 returns users with specific role" do
      professor = user_fixture(%{role: :professor})
      aluno = user_fixture(%{role: :aluno, name: "Aluno Teste"})

      assert Accounts.list_users_by_role(:professor) == [professor]
      assert Accounts.list_users_by_role(:aluno) == [aluno]
    end
  end
end
