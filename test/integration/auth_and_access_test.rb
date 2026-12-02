# Власний код: інтеграційні тести входу, блокування та доступу за ролями (FR-1, FR-10)
require "test_helper"

class AuthAndAccessTest < ActionDispatch::IntegrationTest
  test "реєстрація створює клієнта і відкриває кабінет" do
    post signup_path, params: { user: { name: "Новий Гість", email: "new@example.com", phone: "+380671112233",
                                        password: "Secret12345", password_confirmation: "Secret12345" } }
    assert_redirected_to account_path
    assert_equal "customer", User.find_by(email: "new@example.com").role
  end

  test "клієнт після входу потрапляє в кабінет, персонал — у службову панель" do
    sign_in(create_user)
    assert_redirected_to account_path
    delete logout_path
    sign_in(create_user(role: "manager"))
    assert_redirected_to admin_root_path
  end

  test "після 5 невдалих спроб вхід блокується навіть з правильним паролем" do
    user = create_user
    5.times { post login_path, params: { email: user.email, password: "wrong" } }
    sign_in(user)
    assert_response :unprocessable_entity
    assert_match "заблоковано", response.body
  end

  test "клієнт і гість не мають доступу до службової панелі" do
    get admin_root_path
    assert_redirected_to login_path(back: "/admin")
    sign_in(create_user)
    get admin_bookings_path
    assert_redirected_to login_path(back: "/admin/bookings")
  end

  test "звіти й користувачі доступні лише адміністратору" do
    sign_in(create_user(role: "manager"))
    get admin_reports_path
    assert_redirected_to admin_root_path
    delete logout_path
    sign_in(create_user(role: "admin"))
    get admin_reports_path
    assert_response :success
    get admin_users_path
    assert_response :success
  end
end
