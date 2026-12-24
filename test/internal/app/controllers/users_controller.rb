class UsersController < ApplicationController
  def index
    current_user
    head :ok
  end

  def sign_in
    user = User.find(params[:id])
    session[:user_id] = user.id
    head :ok
  end

  def sign_out
    if params[:scope]
      session.delete(:user_id)
    else
      reset_session
    end
    head :ok
  end

  def impersonate
    user = User.find(params[:id]) if params[:id] != "none"
    impersonate_user(user)
    head :ok
  end

  def stop_impersonating
    stop_impersonating_user
    head :ok
  end
end
