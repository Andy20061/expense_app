class Claim < ApplicationRecord
  belongs_to :user
  belongs_to :society

  enum :status, {
    submitted: "submitted",
    approved:  "approved",
    rejected:  "rejected",
    revised:   "revised"
  }

  validates :title,  presence: true
  validates :amount, numericality: { greater_than: 0 }

  # Rule: approved claims are LOCKED — no further edits of any kind
  before_update :prevent_edit_if_approved

  # Rule: on transition to approved, verify budget sufficiency
  validate :budget_sufficient, if: :approving?

  # Rule: on transition to approved, deduct exactly once
  after_update :deduct_budget_on_approval, if: :just_approved?

  private

  def approving?
    will_save_change_to_status? && status == "approved"
  end

  def just_approved?
    saved_change_to_status? && status == "approved"
  end

  def prevent_edit_if_approved
    if status_was == "approved" && changed?
      errors.add(:base, "Approved claims are locked.")
      throw :abort
    end
  end

  def budget_sufficient
    if society.budget < amount
      errors.add(:base, "Insufficient budget.")
    end
  end

  def deduct_budget_on_approval
    society.decrement!(:budget, amount)
  end
end