class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern
  before_action :require_sign_in
  helper_method :current_user

  private

  def current_user
    return if Time.current.to_i >= session[:expires_at].to_i

    @current_user ||= User.find_by(id: session[:user_id])
  end

  def require_sign_in
    return if current_user

    redirect_to new_session_path, status: :see_other
  end
end
