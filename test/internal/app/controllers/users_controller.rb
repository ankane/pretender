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
    user =
      if params[:id] == "object"
        Struct.new(:id).new(1)
      elsif params[:id] != "none"
        User.find(params[:id])
      end
    impersonate_user(user)
    head :ok
  end

  def stop_impersonating
    stop_impersonating_user
    head :ok
  end
end
