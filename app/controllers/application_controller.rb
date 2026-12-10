class ApplicationController < ActionController::Base
  helper_method :current_user, :logged_in?

  before_action :require_login

  rescue_from ActiveRecord::RecordNotFound, with: :render_not_found

  private

  def current_user
    @current_user ||= User.find_by(id: session[:user_id])
  end

  def logged_in?
    current_user.present?
  end

  def require_login
    unless logged_in?
      flash[:alert] = "You must be logged in."
      redirect_to login_path
    end
  end

  # THE tenant boundary. Every claim lookup goes through this.
  def scoped_claims
    Claim.where(society_id: current_user.society_id)
  end

  def render_not_found
    render plain: "Not Found", status: :not_found
  end
end
