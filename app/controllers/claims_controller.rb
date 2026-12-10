class ClaimsController < ApplicationController
  before_action :set_claim, only: [:show, :approve, :reject, :revise]

  def index
    @claims = scoped_claims.order(created_at: :desc)
  end

  def show; end

  def new
    @claim = Claim.new
  end

  def create
    @claim = scoped_claims.new(claim_params)
    @claim.user = current_user
    @claim.status = "submitted"

    if @claim.save
      redirect_to claims_path, notice: "Claim submitted successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # Member revises a REJECTED claim (own claim only)
  def revise
    unless @claim.user_id == current_user.id && @claim.rejected?
      return redirect_to claims_path, alert: "You cannot revise this claim."
    end

    if @claim.update(status: "revised", receipt: params[:receipt].presence || @claim.receipt)
      redirect_to claims_path, notice: "Claim revised."
    else
      redirect_to claims_path, alert: @claim.errors.full_messages.to_sentence
    end
  end

  # Officer approves someone else's SUBMITTED/REVISED claim
  def approve
    unless current_user.officer?
      return redirect_to claims_path, alert: "Only officers can approve."
    end

    if @claim.user_id == current_user.id
      return redirect_to claims_path, alert: "You cannot approve your own claim."
    end

    if @claim.update(status: "approved")      # model validates budget + deducts
      redirect_to claims_path, notice: "Claim approved."
    else
      redirect_to claims_path, alert: @claim.errors.full_messages.to_sentence
    end
  end

  # Officer rejects
  def reject
    unless current_user.officer?
      return redirect_to claims_path, alert: "Only officers can reject."
    end

    if @claim.update(status: "rejected")
      redirect_to claims_path, notice: "Claim rejected."
    else
      redirect_to claims_path, alert: @claim.errors.full_messages.to_sentence
    end
  end

  private

  def set_claim
    @claim = scoped_claims.find(params[:id])   # 404 if it belongs to another society
  end

  def claim_params
    params.require(:claim).permit(:title, :amount, :receipt)
  end
end