class SessionsController < ApplicationController
  skip_before_action :require_sign_in, only: %i[new create]
  rate_limit to: 10, within: 3.minutes, only: :create

  def new
    redirect_to root_path if current_user
  end

  def create
    credentials = params.expect(login: %i[email password])

    if (user = User.authenticate_by(credentials))
      reset_session
      session[:user_id] = user.id
      session[:expires_at] = 8.hours.from_now.to_i
      redirect_to root_path, status: :see_other
    else
      @email = credentials[:email]
      flash.now[:alert] = "Email or password is incorrect."
      render :new, status: 422
    end
  end

  def destroy
    reset_session
    redirect_to new_session_path, status: :see_other
  end
end
