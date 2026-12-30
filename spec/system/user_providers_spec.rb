require "rails_helper"

RSpec.describe "User form providers", type: :system do
  let(:admin) { create(:user, :admin) }

  it "filters the provider checkboxes as you type, keeping checked ones" do
    providers = %w[Alpha Bravo Charlie Delta Echo Foxtrot Golf Hotel India].map { |name| create(:provider, name: "#{name} clinic") }
    contributor = create(:user).tap { |user| user.update!(providers: [ providers.first ]) }
    login_as(admin)
    wait_and_visit edit_user_path(contributor)

    fill_in "Filter providers", with: "hot"
    expect(page).to have_css(".checklist-item", text: "Hotel clinic", visible: true)
    expect(page).to have_css(".checklist-item", visible: true, count: 1)

    fill_in "Filter providers", with: "zzz"
    expect(page).to have_text("No providers match.")

    fill_in "Filter providers", with: ""
    expect(page).to have_css(".checklist-item", visible: true, count: Provider.count)
    expect(find_field("Alpha clinic", visible: :all)).to be_checked
  end
end
