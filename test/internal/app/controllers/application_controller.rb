class ApplicationController < ActionController::Base
  def current_user
    @current_user ||= User.find(session[:user_id]) if session[:user_id]
  end
  impersonates :user

  def current_account
    @current_account ||= Account.find(session[:account_id]) if session[:account_id]
  end
  impersonates :account
end
