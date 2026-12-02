# Власний код: модель користувача з ролями та блокуванням після невдалих входів (FR-1)
class User < ApplicationRecord
  ROLES = { "customer" => "Клієнт", "manager" => "Менеджер", "admin" => "Адміністратор" }.freeze
  MAX_FAILED_ATTEMPTS = 5
  LOCK_PERIOD = 15.minutes

  has_secure_password # пароль зберігається лише як bcrypt-хеш
  has_many :bookings, dependent: :nullify
  has_many :reviews, dependent: :destroy
  has_many :contact_messages, dependent: :nullify

  before_validation { self.email = email.to_s.strip.downcase }

  validates :name, presence: true, length: { maximum: 100 }
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :phone, format: { with: /\A\+380\d{9}\z/, message: "має бути у форматі +380XXXXXXXXX" }
  validates :role, inclusion: { in: ROLES.keys }
  validates :password, length: { minimum: 8 }, format: { with: /\A(?=.*[[:alpha:]])(?=.*\d).+\z/,
            message: "має містити літери й цифри" }, if: -> { password.present? }

  def staff?
    role.in?(%w[manager admin])
  end

  def admin?
    role == "admin"
  end

  def role_name
    ROLES[role]
  end

  # Обліковий запис тимчасово заблоковано після MAX_FAILED_ATTEMPTS невдалих спроб
  def locked?
    locked_until.present? && locked_until.future?
  end

  def register_failed_login!
    attempts = failed_attempts + 1
    if attempts >= MAX_FAILED_ATTEMPTS
      update_columns(failed_attempts: 0, locked_until: LOCK_PERIOD.from_now)
    else
      update_columns(failed_attempts: attempts)
    end
  end

  def reset_failed_logins!
    update_columns(failed_attempts: 0, locked_until: nil) if failed_attempts.positive? || locked_until
  end
end
