class Society < ApplicationRecord
    has_many :users,  dependent: :destroy
  has_many :claims, dependent: :destroy

  validates :name, presence: true, uniqueness: true
  validates :budget, numericality: { greater_than_or_equal_to: 0 }
end
