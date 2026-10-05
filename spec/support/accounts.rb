module Accounts
  def create_member(username: "learner", role: :member)
    User.create!(username: username, display_name: username.capitalize, email_address: "#{username}@example.test", password: SecureRandom.hex(20), role: role)
  end

  def sign_in(user)
    password = SecureRandom.hex(20)
    user.update!(password: password)
    post session_path, params: { email_address: user.email_address, password: password }
    expect(response).to have_http_status(:redirect)
  end
end
