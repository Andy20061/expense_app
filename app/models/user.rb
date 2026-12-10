class User < ApplicationRecord
  has_secure_password

  belongs_to :society
  has_many   :claims, dependent: :destroy

  ROLES = %w[member officer].freeze

  validates :name,  presence: true
  validates :email, presence: true, uniqueness: { case_sensitive: false },
                    format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :role,  inclusion: { in: ROLES }

  before_save { email.downcase! }

  def officer? = role == "officer"
  def member?  = role == "member"
end
