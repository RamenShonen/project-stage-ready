require "rails_helper"

RSpec.describe Organization, type: :model do
  it "accepts a production house with a name" do
    expect(Organization.new(name: "Aurora Live")).to be_valid
  end

  it "rejects a production house with a blank name" do
    expect(Organization.new(name: "")).not_to be_valid
  end
end
