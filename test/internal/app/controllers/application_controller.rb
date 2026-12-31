class ApplicationController < ActionController::Base
  protected

  def current_user
    @current_user ||= User.find(session[:user_id]) if session[:user_id]
  end
  impersonates :user

  private

  def current_account
    @current_account ||= Account.find(session[:account_id]) if session[:account_id]
  end
  impersonates :account
end
