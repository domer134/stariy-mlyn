# Власний код: модульні тести моделі User — валідації, ролі, блокування входу (FR-1)
require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "email зберігається в нижньому регістрі й має бути унікальним" do
    create_user(email: "Guest@Example.COM")
    duplicate = User.new(name: "Інший", email: "guest@example.com", phone: "+380501112233", password: "Secret12345")
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:email], "вже використовується"
  end

  test "пароль має містити щонайменше 8 символів, літери й цифри" do
    user = User.new(name: "Тест", email: "a@example.com", phone: "+380501112233", password: "коротк1")
    assert_not user.valid?
    user.password = "тількилітери"
    assert_not user.valid?
    user.password = "Літери12345"
    assert user.valid?
  end

  test "телефон приймається лише у форматі +380XXXXXXXXX" do
    user = create_user
    user.phone = "0501112233"
    assert_not user.valid?
  end

  test "ролі персоналу" do
    assert create_user(role: "manager").staff?
    assert create_user(role: "admin").admin?
    assert_not create_user.staff?
  end

  test "після 5 невдалих спроб обліковий запис блокується на 15 хвилин" do
    user = create_user
    4.times { user.register_failed_login! }
    assert_not user.locked?
    user.register_failed_login!
    assert user.reload.locked?
    assert_in_delta 15.minutes.from_now, user.locked_until, 5.seconds
  end

  test "блокування знімається після успішного входу або після закінчення строку" do
    user = create_user
    5.times { user.register_failed_login! }
    travel 16.minutes do
      assert_not user.reload.locked?
    end
    user.reset_failed_logins!
    assert_nil user.reload.locked_until
  end
end
