require 'rails_helper'

RSpec.describe User, type: :model do
  it "rejects short passwords" do
    user = User.new(username: "tester", display_name: "Tester", email_address: "tester@example.test", password: SecureRandom.hex(3))
    expect(user).not_to be_valid
    expect(user.errors[:password]).to be_present
  end
end
