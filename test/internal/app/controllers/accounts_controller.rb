class AccountsController < ApplicationController
  def index
    current_account
    head :ok
  end

  def sign_in
    account = Account.find(params.extract_value(:id))
    session[:account_id] = account.id
    head :ok
  end

  def sign_out
    reset_session
    head :ok
  end

  def impersonate
    account = Account.find(params.extract_value(:id))
    impersonate_account(account)
    head :ok
  end

  def stop_impersonating
    stop_impersonating_account
    head :ok
  end
end
