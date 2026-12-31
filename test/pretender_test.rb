require_relative "test_helper"

class PretenderTest < ActionDispatch::IntegrationTest
  def setup
    super
    User.delete_all
  end

  def test_impersonate
    admin = User.create!(name: "Admin")
    user = User.create!(name: "User")

    sign_in(admin)

    impersonate_user(user)
    assert_equal user, current_user
    assert_equal admin, true_user
    assert_equal session[:impersonated_user_id], user.id

    visit_page
    assert_equal user, current_user
    assert_equal admin, true_user
    assert_equal session[:impersonated_user_id], user.id
  end

  def test_impersonate_no_resource
    admin = User.create!(name: "Admin")

    sign_in(admin)

    error = assert_raises(ArgumentError) do
      post impersonate_user_url("none")
    end
    assert_equal "No resource to impersonate", error.message
  end

  def test_impersonate_signed_out
    user = User.create!(name: "User")

    error = assert_raises(Pretender::Error) do
      post impersonate_user_url(user)
    end
    assert_equal "Must be logged in to impersonate", error.message
  end

  def test_impersonate_object
    admin = User.create!(name: "Admin")

    sign_in(admin)

    error = assert_raises(Pretender::Error) do
      post impersonate_user_url("object")
    end
    assert_equal "Cannot impersonate resource", error.message
  end

  def test_impersonate_self
    admin = User.create!(name: "Admin")
    user = User.create!(name: "User")

    sign_in(admin)
    impersonate_user(admin)

    impersonate_user(user)
    assert_equal user, current_user
    assert_equal admin, true_user

    impersonate_user(admin)
    assert_equal admin, current_user
    assert_equal admin, true_user

    visit_page
    assert_equal admin, current_user
    assert_equal admin, true_user
  end

  def test_stop_impersonating
    admin = User.create!(name: "Admin")
    user = User.create!(name: "User")

    sign_in(admin)
    impersonate_user(user)

    visit_page
    assert_equal user, current_user
    assert_equal admin, true_user
    refute_nil session[:impersonated_user_id]

    stop_impersonating_users
    assert_equal admin, current_user
    assert_equal admin, true_user
    assert_nil session[:impersonated_user_id]

    visit_page
    assert_equal admin, current_user
    assert_equal admin, true_user
    assert_nil session[:impersonated_user_id]
  end

  def test_signed_out
    visit_page
    assert_nil current_user
    assert_nil true_user
  end

  def test_sign_out
    admin = User.create!(name: "Admin")
    user = User.create!(name: "User")

    sign_in(admin)

    impersonate_user(user)
    assert_equal user, current_user
    assert_equal admin, true_user

    sign_out
    assert_nil current_user
    assert_nil true_user

    visit_page
    assert_nil current_user
    assert_nil true_user
  end

  def test_sign_out_scope
    admin = User.create!(name: "Admin")
    user = User.create!(name: "User")

    sign_in(admin)

    impersonate_user(user)
    assert_equal user, current_user
    assert_equal admin, true_user

    sign_out(:user)

    assert_output(nil, /Stopping impersonation due to safety check/) do
      visit_page
    end
    assert_nil current_user
    assert_nil true_user

    assert_output(nil, "") do
      visit_page
    end
    assert_nil current_user
    assert_nil true_user
  end

  def test_missing_resource
    admin = User.create!(name: "Admin")
    user = User.create!(name: "User")

    sign_in(admin)
    impersonate_user(user)
    user.destroy!

    error = assert_raises(Pretender::ImpersonationError) do
      visit_page
    end
    assert_equal "Missing resource", error.message
  end

  def test_composite_primary_key
    skip if mongoid?

    Account.delete_all

    admin = Account.create!(city_id: 1, name: "Admin")
    account = Account.create!(city_id: 1, name: "User")

    post sign_in_account_url(admin)
    assert_response :success

    post impersonate_account_url(account)
    assert_response :success
    assert_equal account, controller.send(:current_account)
    assert_equal admin, controller.send(:true_account)
    assert_equal session[:impersonated_account_id], account.id

    get accounts_url
    assert_response :success
    assert_equal account, controller.send(:current_account)
    assert_equal admin, controller.send(:true_account)
    assert_equal session[:impersonated_account_id], account.id
  end

  def test_visibility
    assert ApplicationController.protected_method_defined?(:current_user)
    assert ApplicationController.protected_method_defined?(:true_user)
    assert ApplicationController.protected_method_defined?(:impersonate_user)
    assert ApplicationController.protected_method_defined?(:stop_impersonating_user)

    assert ApplicationController.private_method_defined?(:current_account)
    assert ApplicationController.private_method_defined?(:true_account)
    assert ApplicationController.protected_method_defined?(:impersonate_account)
    assert ApplicationController.protected_method_defined?(:stop_impersonating_account)
  end

  private

  def current_user
    controller.send(:current_user)
  end

  def true_user
    controller.send(:true_user)
  end

  def sign_in(user)
    post sign_in_user_url(user)
    assert_response :success
  end

  def sign_out(scope = nil)
    post sign_out_users_url(scope: scope)
    assert_response :success
  end

  def impersonate_user(user)
    post impersonate_user_url(user)
    assert_response :success
  end

  def stop_impersonating_users
    post stop_impersonating_users_url
    assert_response :success
  end

  def visit_page
    get users_url
    assert_response :success
  end

  def mongoid?
    defined?(Mongoid)
  end
end
