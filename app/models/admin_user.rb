class AdminUser < ApplicationRecord
  def self.ransackable_attributes(auth_object = nil)
    ["created_at", "email", "encrypted_password", "id", "remember_created_at", "reset_password_sent_at", "reset_password_token", "updated_at"]
  end

  devise :database_authenticatable,
         :recoverable, :rememberable, :validatable
end
