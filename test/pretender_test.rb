require_relative "test_helper"

class PretenderTest < ActionDispatch::IntegrationTest
  def setup
    User.delete_all
  end

  def test_impersonate
    admin = User.create!(name: "Admin")
    user = User.create!(name: "User")

    sign_in(admin)
    impersonate_user(user)

    assert_equal user, current_user
    assert_equal admin, true_user

    get users_url
    assert_response :success

    assert_equal user, current_user
    assert_equal admin, true_user
  end

  def test_impersonate_no_resource
    admin = User.create!(name: "Admin")

    sign_in(admin)

    post impersonate_user_url("none")
    assert_error "No resource to impersonate"
  end

  def test_impersonate_signed_out
    user = User.create!(name: "User")

    post impersonate_user_url(user)
    assert_error "Must be logged in to impersonate"
  end

  def test_stop_impersonating
    admin = User.create!(name: "Admin")
    user = User.create!(name: "User")

    sign_in(admin)
    impersonate_user(user)

    assert_equal user, current_user
    assert_equal admin, true_user

    stop_impersonating_users

    assert_equal admin, current_user
    assert_equal admin, true_user
  end

  def test_signed_out
    get users_url
    assert_response :success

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
      assert_nil current_user
    end
    assert_nil true_user
  end

  def test_deleted_resource
    admin = User.create!(name: "Admin")
    user = User.create!(name: "User")

    sign_in(admin)
    impersonate_user(user)

    assert_equal user, current_user

    user.destroy!
    get users_url
    assert_response :success

    assert_output(nil, /Stopping impersonation due to missing resource/) do
      assert_equal admin, current_user
    end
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

    assert_equal account, controller.current_account
    assert_equal admin, controller.true_account

    get accounts_url
    assert_response :success

    assert_equal account, controller.current_account
    assert_equal admin, controller.true_account
  end

  private

  def current_user
    controller.current_user
  end

  def true_user
    controller.true_user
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

  def assert_error(expected)
    assert_response :internal_server_error
    assert_match expected, response.body
  end

  def mongoid?
    defined?(Mongoid)
  end
end
